-- Format Clojure with cljfmt (installed at /home/linuxbrew/.linuxbrew/bin/cljfmt).
-- LazyVim formats on save by default: <leader>cf formats by hand, <leader>uf turns format-on-save off/on.
-- cljfmt fixes indentation and trailing spaces. It keeps your line breaks, so a :params vector you wrote
-- one pair per line stays that way; it does not split or join lines itself.
return {
  "stevearc/conform.nvim",
  opts = {
    formatters_by_ft = {
      clojure = { "cljfmt" },
    },
  },
}
