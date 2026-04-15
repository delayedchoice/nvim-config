return {
  {
    "nvim-telescope/telescope.nvim",
    opts = {
      pickers = {
        buffers = {
          sort_mru = true, -- Sorts all buffers after most recent used
          ignore_current_buffer = true, -- If true, don't show the current buffer in the list
          sort_lastused = true, -- Sorts the current and last buffer to the top
        },
      },
    },
  },
}
