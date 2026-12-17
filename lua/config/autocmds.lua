-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Clojure: "(" typed right before a word pairs and leaves a space after the
-- ")", so  #(|inc xs)  becomes  #(|) inc xs  instead of gluing onto the word.
-- Anything else falls through to mini.pairs.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("clojure_paren_space", { clear = true }),
  pattern = { "clojure", "fennel" },
  callback = function(ev)
    vim.keymap.set("i", "(", function()
      local line = vim.api.nvim_get_current_line()
      local col = vim.api.nvim_win_get_cursor(0)[2]
      local prev = line:sub(col, col)
      local next = line:sub(col + 1, col + 1)
      if next:match("[%w_*+!?<>=%-]") and prev ~= "\\" then
        return "() " .. vim.keycode("<Left><Left>")
      end
      return require("mini.pairs").open("()", "[^\\].")
    end, { buffer = ev.buf, expr = true, replace_keycodes = false, desc = "Paren, spaced before a word" })
  end,
})

-- Don't continue comments when opening a line with o/O (or Enter in insert
-- mode). Done on FileType because filetype plugins reset formatoptions.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("no_comment_continuation", { clear = true }),
  callback = function()
    vim.opt_local.formatoptions:remove({ "r", "o" })
  end,
})

-- ;K in Clojure buffers: docs for the word under the cursor, like Conjure's
-- own K, but also understands UGen and synth keywords (:saw:ar, :pad) when
-- clojure-collider is on the classpath. Falls back to clojure.repl/doc.
-- Scheduled so it lands after Conjure sets its own mapping.
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("clojure_collider_doc", { clear = true }),
  pattern = "clojure",
  callback = function(ev)
    vim.schedule(function()
      if not vim.api.nvim_buf_is_valid(ev.buf) then return end
      vim.keymap.set("n", "<localleader>K", function()
        local word = vim.fn.expand("<cword>")
        -- keywords can't go to clojure.repl/doc (it won't even compile)
        local fallback = word:sub(1, 1) == ":"
            and '(println "no docs: clojure-collider.lookup is not on the classpath")'
            or ("(clojure.repl/doc " .. word .. ")")
        local code = string.format(
          '(do (require (quote clojure.repl)) (if-let [f (try (requiring-resolve (quote clojure-collider.lookup/doc-word)) (catch Throwable _ nil))] (f %s) %s))',
          vim.json.encode(word), fallback)
        vim.cmd("ConjureEval " .. code)
      end, { buffer = ev.buf, desc = "Docs: UGen/synth keyword or symbol" })
    end)
  end,
})
require("pdfview").setup()
