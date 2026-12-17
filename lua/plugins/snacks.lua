return {
  {
    "folke/snacks.nvim",
    opts = {
      -- Inline images (e.g. Gaia sky cutouts). Only PNG works without
      -- ImageMagick. iTerm2 isn't auto-detected as Kitty-protocol capable;
      -- `force = true` skips the terminal check; verified working in
      -- iTerm2 -> ssh -> tmux (SNACKS_WEZTERM=1 gave the same result).
      image = { enabled = true, force = true },
      picker = {
        sources = {
          buffers = {
            current = false, -- leave out the buffer you're in, so the previous one is selected
          },
        },
      },
    },
  },
}
