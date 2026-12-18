-- Completion from the REPL as you type (blink.cmp), keys to silence the server (;.) and sound again
-- (;,), and ;lv opening the Conjure log without moving the cursor into it.
--
-- (s/tw  ->  a list that includes tweak!, from what the connected REPL knows. Conjure asks the REPL
-- (cider-nrepl's completions); the namespace in the buffer must have been evaluated there, so that
-- an alias like `s` is known.)
--
-- LazyVim's blink.cmp can use nvim-cmp sources through blink.compat: it adds every name listed in
-- `sources.compat` as a provider. cmp-conjure (by PaterJason, separate from Conjure) is the nvim-cmp
-- source that hands Conjure's completions over.
-- Conjure's own ;lv always moves the cursor into the new log window and has no setting to stop that.
-- Turn its mapping off (read when Conjure loads, so it is set here, as the spec files are read) and
-- define ;lv below, which opens the log and goes back to the window you were in.
vim.g["conjure#mapping#log_vsplit"] = false
-- Conjure starts its own babashka REPL (`bb nrepl-server`) when it finds no .nrepl-port. ;lJ deletes that file
-- while the JVM restarts, so it would; and on nvim 0.13 its exit hook fails with
-- "E117: Unknown function: ConjureProcessOnExit". The project's own REPL (;lj, clj-repl.lua) is the one wanted.
vim.g["conjure#client#clojure#nrepl#connection#auto_repl#enabled"] = false

return {
  {
    "saghen/blink.cmp",
    optional = true,
    -- blink.compat first: cmp-conjure expects nvim-cmp's `require("cmp")`, which blink.compat provides.
    -- LazyVim lists it as optional, so it is only installed when something asks for it, as here.
    dependencies = { "saghen/blink.compat", "PaterJason/cmp-conjure" },
    opts = {
      sources = {
        compat = { "conjure" },
        providers = {
          conjure = {
            -- above the buffer's words and snippets, so the library's functions come first
            score_offset = 100,
          },
        },
      },
    },
  },

  -- ;u undo, ;S show the piece, ;H halt the session (capital, so it is not hit by accident)
  -- ;X  clean slate: forget every def (the registry) and halt the session; then evaluate the one piece's
  --      ns and (start!). The registry holds the defs of EVERY ns you have evaluated, so a restart brings
  --      all of them back: that is how two pieces end up playing at once.
  -- ;.  stops all sound on the server (Cmd-. in SC IDE): patterns and feeds stop, queued messages are
  -- cleared and every node is freed. The state is not changed and the server keeps running.
  {
    "Olical/conjure",
    optional = true,
    keys = {
      {
        "<localleader>.",
        "<cmd>ConjureEval (patterns.session/silence!)<cr>",
        ft = "clojure",
        desc = "Silence the server (Cmd-. in SC IDE)",
      },
      {
        "<localleader>,",
        "<cmd>ConjureEval (patterns.session/resume!)<cr>",
        ft = "clojure",
        desc = "Sound again after silence! (restart! keeping your edits)",
      },
      {
        "<localleader>u",
        "<cmd>ConjureEval (patterns.session/undo!)<cr>",
        ft = "clojure",
        desc = "Undo the last change to the piece",
      },
      {
        "<localleader>S",
        "<cmd>ConjureEval (patterns.session/show)<cr>",
        ft = "clojure",
        desc = "Show the piece (tempo, synthdefs, parts, layers, patterns)",
      },
      {
        "<localleader>H",
        "<cmd>ConjureEval (patterns.session/halt!)<cr>",
        ft = "clojure",
        desc = "Halt the session (stop sound and quit/leave the server)",
      },
      {
        "<localleader>X",
        "<cmd>ConjureEval (do (patterns.registry/clear!) (patterns.session/halt!))<cr>",
        ft = "clojure",
        desc = "Clean slate: forget all defs and halt (then eval one ns, (start!))",
      },
      {
        "<localleader>lv",
        function()
          local from = vim.api.nvim_get_current_win()
          require("conjure.log").vsplit()
          if vim.api.nvim_win_is_valid(from) then
            vim.api.nvim_set_current_win(from)
          end
        end,
        ft = "clojure",
        desc = "Conjure log in a vertical split (cursor stays here)",
      },
      {
        -- Replaces Conjure's own <localleader>ll for me: that one only moves the cursor in log windows that
        -- are already open, and stopped part way. This opens the log if it is closed, puts its last line at
        -- the bottom of the window, and leaves the cursor where it was.
        "<localleader>lb",
        function()
          local function log_win()
            for _, w in ipairs(vim.api.nvim_list_wins()) do
              local name = vim.api.nvim_buf_get_name(vim.api.nvim_win_get_buf(w))
              if name:find("conjure-log-", 1, true) then
                return w
              end
            end
          end
          local from = vim.api.nvim_get_current_win()
          local w = log_win()
          if not w then
            require("conjure.log").vsplit()
            w = log_win()
          end
          if w then
            local buf = vim.api.nvim_win_get_buf(w)
            vim.api.nvim_win_set_cursor(w, { vim.api.nvim_buf_line_count(buf), 0 })
            vim.api.nvim_win_call(w, function()
              vim.cmd("normal! zb")
            end)
          end
          if vim.api.nvim_win_is_valid(from) then
            vim.api.nvim_set_current_win(from)
          end
        end,
        ft = "clojure",
        desc = "Conjure log: open it if closed, jump to its last line (cursor stays here)",
      },
    },
  },
}
