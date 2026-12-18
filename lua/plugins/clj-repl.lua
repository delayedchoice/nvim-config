-- Run the project's REPL inside nvim, so there is no separate terminal window to look after.
--
--   <localleader>lj   REPL: start it in a bottom terminal; if it is running, show/hide that window
--   <localleader>lJ   REPL: restart it (kill the JVM, start a new one, reconnect Conjure)
--
-- The REPL is `clojure -M:repl/conjure` (see the project's deps.edn), run in the directory that holds
-- deps.edn, found upward from the current file. It writes .nrepl-port there; the old one is deleted
-- before a start, and when the new one appears Conjure is told to connect with :ConjureConnect, so
-- an already-open buffer is connected again after a restart.
--
-- The JVM belongs to nvim: quitting nvim stops the REPL (and the piece's state with it).

local repl = { buf = nil, job = nil }

local function alive()
  return repl.job ~= nil and vim.fn.jobwait({ repl.job }, 0)[1] == -1
end

local function repl_win()
  if repl.buf and vim.api.nvim_buf_is_valid(repl.buf) then
    for _, w in ipairs(vim.api.nvim_list_wins()) do
      if vim.api.nvim_win_get_buf(w) == repl.buf then
        return w
      end
    end
  end
end

-- connect Conjure once the new REPL has written its port file (up to a minute)
local function connect_when_ready(root)
  local port_file = root .. "/.nrepl-port"
  local tries = 0
  local timer = vim.uv.new_timer()
  timer:start(
    500,
    500,
    vim.schedule_wrap(function()
      tries = tries + 1
      if vim.uv.fs_stat(port_file) then
        timer:stop()
        timer:close()
        vim.defer_fn(function()
          pcall(vim.cmd, "ConjureConnect")
        end, 500)
      elseif tries > 120 or not alive() then
        timer:stop()
        timer:close()
      end
    end)
  )
end

local function start()
  local root = vim.fs.root(0, "deps.edn") or vim.fn.getcwd()
  os.remove(root .. "/.nrepl-port")
  local from = vim.api.nvim_get_current_win()
  vim.cmd("botright 15new")
  repl.buf = vim.api.nvim_get_current_buf()
  repl.job = vim.fn.jobstart({ "clojure", "-M:repl/conjure" }, {
    term = true,
    cwd = root,
    on_exit = function()
      repl.job = nil
    end,
  })
  vim.bo[repl.buf].buflisted = false
  vim.bo[repl.buf].bufhidden = "hide"
  vim.api.nvim_set_current_win(from)
  connect_when_ready(root)
  vim.notify("REPL starting in " .. root)
end

local function toggle()
  if not alive() then
    return start()
  end
  local w = repl_win()
  if w then
    vim.api.nvim_win_hide(w)
  else
    local from = vim.api.nvim_get_current_win()
    vim.cmd("botright 15split")
    vim.api.nvim_win_set_buf(0, repl.buf)
    vim.api.nvim_set_current_win(from)
  end
end

local function restart()
  if alive() then
    local job, buf = repl.job, repl.buf
    vim.fn.jobstop(job)
    vim.fn.jobwait({ job }, 5000)
    local w = repl_win()
    if w then
      vim.api.nvim_win_close(w, true)
    end
    if buf and vim.api.nvim_buf_is_valid(buf) then
      vim.api.nvim_buf_delete(buf, { force = true })
    end
  end
  start()
end

return {
  {
    "Olical/conjure",
    optional = true,
    keys = {
      { "<localleader>lj", toggle, ft = "clojure", desc = "REPL: start, or show/hide its window" },
      { "<localleader>lJ", restart, ft = "clojure", desc = "REPL: restart (new JVM, reconnect Conjure)" },
    },
  },
}
