-- every spec file under the "plugins" directory will be loaded automatically by lazy.nvim
--
-- In your plugin files, you can:
-- * add extra plugins
-- * disable/enabled LazyVim plugins
-- * override the configuration of LazyVim plugins
return {
  -- add vim-sexp-mappings-for-regular-people
  -- { "tpope/vim-sexp-mappings-for-regular-people" },
  { "tpope/vim-surround" },
  -- paredit owns `af`/`if` (a form) in Clojure buffers. LazyVim's clojure extra loads it on the first file
  -- event, so the first `vaf` could reach mini.ai instead (which has no clojure treesitter textobjects and
  -- errors). Loading it at startup puts its FileType autocmd and mappings in place before any buffer opens.
  { "julienvincent/nvim-paredit", lazy = false, opts = {} },
  -- flash: keep `s` (jump), turn off LazyVim's `S` (Flash Treesitter) because
  -- vim-surround needs `S` in visual mode (<Plug>VSurround). Done here, not by
  -- editing LazyVim's own files, so it survives updates.
  {
    "folke/flash.nvim",
    keys = {
      {
        "s",
        mode = { "n", "x", "o" },
        function()
          require("flash").jump()
        end,
        desc = "Flash",
      },
      { "S", mode = { "n", "x", "o" }, false },
    },
  },
  {
    "nvim-mini/mini.pairs",
    opts = {
      skip_unbalanced = true,
      -- LazyVim's default also skips pairing before a word (%w), so "(" typed
      -- right before one inserts no ")" and the form silently swallows the
      -- word. In Lisp you want the pair there, so %w is dropped.
      skip_next = [=[[%%%'%[%\"%.%`%$]]=],
    },
  },
  { "tpope/vim-dispatch" },
  { "tpope/vim-fugitive" },
  { "clojure-vim/vim-jack-in" },
  { "radenling/vim-dispatch-neovim" },
  {
    "Olical/conjure",
    ft = { "clojure", "fennel" },
    lazy = true,
    init = function()
      vim.g["conjure#log#jump_to_latest#enabled"] = true
      vim.g["conjure#log#jump_to_latest#cursor_scroll_position"] = "bottom"
      vim.g["conjure#log#hud#enabled"] = false
    end,
  },
  --{
  --  "gpanders/nvim-parinfer",
  --  init = function()
  --    -- Set configuration options here
  --    --vim.g["parinfer_mode"] = "smart"
  --  end,
  --  --dependencies = { "PaterJason/cmp-conjure" }, -- Optional: if you want completion integration
  --},

  -- Code Companion - AI-powered inline code completions using your local Qwen3.5:9b via Ollama
  {
    "olimorris/codecompanion.nvim",
    version = "*", -- Use latest release or remove for all versions
    dependencies = {
      "nvim-lua/plenary.nvim", -- Required dependency
      "j-hui/fidget.nvim",
    },
    enabled = true,
    opts = {
      backend = "ollama", -- Use Ollama as your LLM provider
      model = {
        path = "ollama/qwen3.5:9b", -- Your local Qwen model
        temperature = 0.7, -- For more creative completions (vibe coding!)
        maxTokens = 8192,
      },
      interactions = {
        chat = {
          -- You can specify an adapter by name and model (both ACP and HTTP)
          adapter = {
            name = "ollama",
            model = "qwen3.5:9b",
          },
        },
        inline = {
          -- You can specify an adapter by name and model (both ACP and HTTP)
          adapter = {
            name = "ollama",
            model = "qwen3.5:9b",
          },
        },
        cmd = {
          -- You can specify an adapter by name and model (both ACP and HTTP)
          adapter = {
            name = "ollama",
            model = "qwen3.5:9b",
          },
        },
        -- Or, just specify the adapter by name
        --inline = {
        --  adapter = "anthropic",
        --},
        --cmd = {
        --  adapter = "openai",
        --},
        --background = {
        --  adapter = {
        --    name = "ollama",
        --    model = "qwen-7b-instruct",
        --  },
        --},
      },
    },
    config = function(_, opts)
      local codecompanion = require("codecompanion")

      -- Configure the plugin with your options
      codecompanion.setup(opts)
      local progress = require("fidget.progress")
      local handles = {}
      local group = vim.api.nvim_create_augroup("CodeCompanionFidget", {})

      vim.api.nvim_create_autocmd("User", {
        pattern = "CodeCompanionRequestStarted",
        group = group,
        callback = function(e)
          handles[e.data.id] = progress.handle.create({
            title = "CodeCompanion",
            message = "Thinking...",
            lsp_client = { name = e.data.adapter.formatted_name },
          })
        end,
      })

      vim.api.nvim_create_autocmd("User", {
        pattern = "CodeCompanionRequestFinished",
        group = group,
        callback = function(e)
          local h = handles[e.data.id]
          if h then
            h.message = e.data.status == "success" and "Done" or "Failed"
            h:finish()
            handles[e.data.id] = nil
          end
        end,
      })
      -- Add keybindings for easy access (fixing <leader>ac issue!)
      vim.keymap.set("n", "<leader>ca", function()
        codecompanion.chat()
      end, { desc = "Open chat buffer" })

      vim.keymap.set("n", "<leader>ci", function()
        codecompanion.inline_assistant()
      end, { desc = "Inline AI assistant" })

      vim.keymap.set("n", "<leader>ac", function()
        codecompanion.chat()
      end, { desc = "Chat buffer (alternate)" })
    end,
  },
  {
    "saghen/blink.cmp",
    optional = true,
    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      -- 'default' for mappings similar to built-in completion
      -- 'super-tab' for mappings similar to vscode (tab to accept, arrow keys to navigate)
      -- 'enter' for mappings similar to 'super-tab' but with 'enter' to accept
      -- see the "default configuration" section below for full documentation on how to define
      -- your own keymap.

      keymap = {
        preset = "super-tab",
      },
    },
  },
}
