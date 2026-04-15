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
  { "tpope/vim-dispatch" },
  { "tpope/vim-fugitive" },
  { "clojure-vim/vim-jack-in" },
  { "radenling/vim-dispatch-neovim" },
  {
    "Olical/conjure",
    ft = { "clojure", "fennel" }, -- Add any other languages you need
    lazy = true,
    init = function()
      -- Set configuration options here
      vim.g["conjure#log#jump_to_latest#enabled"] = true
      --vim.g["conjure#log#jump_to_latest#cursor_scroll_position"] = "top"
      -- vim.g["conjure#debug"] = true -- Uncomment for verbose logging
      vim.g["conjure#log#hud#enabled"] = false
    end,
    --dependencies = { "PaterJason/cmp-conjure" }, -- Optional: if you want completion integration
  },
  --{
  --  "gpanders/nvim-parinfer",
  --  init = function()
  --    -- Set configuration options here
  --    --vim.g["parinfer_mode"] = "smart"
  --  end,
  --  --dependencies = { "PaterJason/cmp-conjure" }, -- Optional: if you want completion integration
  --},
}
