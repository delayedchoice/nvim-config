-- Minimal paged PDF viewer on top of snacks.nvim images.
-- Rasterises every page with `pdftoppm` (poppler-utils; no ImageMagick needed),
-- then shows one page at a time, centred, in its own tab.
-- Keys: n / <Space> / <PageDown> / ]  next   p / <PageUp> / [  previous
--       g first   G last   <N>G go to page N   q close
local M = {}

local function cache_dir(pdf)
  local st = vim.uv.fs_stat(pdf)
  local key = vim.fn.sha256(pdf .. (st and st.mtime.sec or 0)):sub(1, 12)
  return vim.fn.stdpath("cache") .. "/pdfview/" .. key
end

local function render(pdf)
  local dir = cache_dir(pdf)
  if #vim.fn.glob(dir .. "/p-*.png", false, true) == 0 then
    vim.fn.mkdir(dir, "p")
    vim.notify("pdfview: rendering pages...")
    local out = vim.fn.system({ "pdftoppm", "-r", "110", "-png", pdf, dir .. "/p" })
    if vim.v.shell_error ~= 0 then
      vim.notify("pdfview: pdftoppm failed: " .. out, vim.log.levels.ERROR)
      return nil
    end
  end
  local pages = vim.fn.glob(dir .. "/p-*.png", false, true)
  table.sort(pages)
  return pages
end

-- Centre every page PNG on a W x H canvas (cached next to the pages).
function M.pad(pages, W, H)
  local dir = vim.fn.fnamemodify(pages[1], ":h") .. ("/pad_%dx%d"):format(W, H)
  vim.fn.mkdir(dir, "p")
  local script = [[
import sys
from PIL import Image
W, H, out = int(sys.argv[1]), int(sys.argv[2]), sys.argv[3]
for f in sys.argv[4:]:
    im = Image.open(f).convert("RGB")
    s = min(W / im.width, H / im.height)
    im = im.resize((max(1, int(im.width * s)), max(1, int(im.height * s))), Image.LANCZOS)
    c = Image.new("RGB", (W, H), (34, 34, 34))
    c.paste(im, ((W - im.width) // 2, (H - im.height) // 2))
    c.save(out + "/" + f.rsplit("/", 1)[1])
]]
  local todo = {}
  for _, f in ipairs(pages) do
    if vim.fn.filereadable(dir .. "/" .. vim.fn.fnamemodify(f, ":t")) == 0 then todo[#todo + 1] = f end
  end
  if #todo > 0 then
    local py = vim.fn.expand("~/.pyenv/versions/3.14.3/bin/python3")
    if vim.fn.executable(py) == 0 then py = vim.fn.exepath("python3") end
    local cmd = { py, "-c", script, tostring(W), tostring(H), dir }
    vim.list_extend(cmd, todo)
    local o = vim.fn.system(cmd)
    if vim.v.shell_error ~= 0 then
      vim.notify("pdfview: padding failed (needs python3 with Pillow): " .. o, vim.log.levels.ERROR)
      return nil
    end
  end
  local out = {}
  for _, f in ipairs(pages) do out[#out + 1] = dir .. "/" .. vim.fn.fnamemodify(f, ":t") end
  return out
end

function M.open(pdf)
  pdf = vim.fn.fnamemodify(pdf, ":p")
  if vim.fn.executable("pdftoppm") == 0 then
    return vim.notify("pdfview: install poppler-utils (pdftoppm)", vim.log.levels.ERROR)
  end
  local pages = render(pdf)
  if not pages or #pages == 0 then return end

  -- Own tab with ONE full-size window. snacks mis-places images in windows that do
  -- not start at column 0 (seen in iTerm2 -> tmux), so instead of spacer windows the
  -- page is pre-padded into a canvas with the window's aspect ratio; snacks then
  -- fits that canvas to the whole window and the page lands in the centre.
  vim.cmd("tabnew")
  local tab = vim.api.nvim_get_current_tabpage()
  local mid = vim.api.nvim_get_current_win()
  for k, v in pairs({ number = false, relativenumber = false, signcolumn = "no",
    foldcolumn = "0", cursorline = false, list = false, fillchars = "eob: " }) do
    vim.wo[mid][k] = v
  end
  vim.wo[mid].statusline = "%#Title# " .. vim.fn.fnamemodify(pdf, ":t") .. "  page %{get(g:,'pdfview_page','')}"
  vim.o.laststatus = math.max(vim.o.laststatus, 2)
  local cw, ch = 9, 18
  local ok, sz = pcall(function() return Snacks.image.terminal.size() end)
  if ok and sz and sz.cell_width and sz.cell_width > 0 and sz.cell_height and sz.cell_height > 0 then
    cw, ch = sz.cell_width, sz.cell_height
  end
  local W = vim.api.nvim_win_get_width(mid) * cw
  local H = vim.api.nvim_win_get_height(mid) * ch
  pages = M.pad(pages, W, H)
  if not pages then return end

  local n = 1
  local shown = {}
  local close
  local function show(i)
    n = math.max(1, math.min(#pages, i))
    vim.g.pdfview_page = n .. "/" .. #pages
    vim.api.nvim_set_current_win(mid)
    -- snacks can leave a page buffer flagged as modified while it prepares the image; with
    -- LazyVim's `confirm` that makes `edit` ask "Save changes?" and wait. A page is a throwaway
    -- render, so there is nothing to save.
    local cur = vim.api.nvim_get_current_buf()
    if shown[cur] then vim.bo[cur].modified = false end
    vim.cmd("silent edit " .. vim.fn.fnameescape(pages[n]))
    local buf = vim.api.nvim_get_current_buf()
    shown[buf] = true
    vim.bo[buf].bufhidden = "wipe"
    local function map(keys, fn)
      for _, k in ipairs(type(keys) == "table" and keys or { keys }) do
        vim.keymap.set("n", k, fn, { buffer = buf, nowait = true })
      end
    end
    map({ "n", "<Space>", "<PageDown>", "]", "<Right>", "j" }, function() show(n + 1) end)
    map({ "p", "<PageUp>", "[", "<Left>", "k" }, function() show(n - 1) end)
    map("g", function() show(1) end)
    map("G", function() show(vim.v.count > 0 and vim.v.count or #pages) end)
    map({ "q" }, function() close() end)
    vim.cmd("redrawstatus!")
  end
  close = function()
    -- close the tab; the page buffer wipes itself, which also removes its image
    for buf in pairs(shown) do
      if vim.api.nvim_buf_is_valid(buf) then vim.bo[buf].modified = false end
    end
    if vim.api.nvim_tabpage_is_valid(tab) and #vim.api.nvim_list_tabpages() > 1 then
      vim.cmd("tabclose " .. vim.api.nvim_tabpage_get_number(tab))
    else
      vim.cmd("enew")
    end
  end
  show(1)
end

function M.setup()
  vim.api.nvim_create_user_command("Pdf", function(a)
    M.open(a.args ~= "" and a.args or vim.api.nvim_buf_get_name(0))
  end, { nargs = "?", complete = "file" })
  -- opening a .pdf file shows it in the viewer instead of snacks' single-page image
  vim.api.nvim_create_autocmd("BufReadCmd", {
    group = vim.api.nvim_create_augroup("pdfview", { clear = true }),
    pattern = "*.pdf",
    callback = function(ev)
      local file = ev.file
      vim.schedule(function()
        if vim.api.nvim_buf_is_valid(ev.buf) and #vim.api.nvim_list_wins() > 1 then
          pcall(vim.api.nvim_buf_delete, ev.buf, { force = true })
        end
        M.open(file)
      end)
    end,
  })
end

return M
