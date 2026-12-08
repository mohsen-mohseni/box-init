return {
  -- Monokai Pro colorscheme matching your Ghostty terminal
  {
    "loctvl842/monokai-pro.nvim",
    lazy = false,
    priority = 1000,
    opts = {
      transparent_background = false,
      terminal_colors = true,
      devicons = true,
      filter = "pro", -- classic | octagon | pro | machine | ristretto | spectrum
      inc_search = "background",
      background_clear = {
        "float_win",
        "toggleterm",
        "telescope",
        "which-key",
        "neo-tree",
      },
    },
  },

  -- Set Monokai Pro as the default LazyVim colorscheme
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "monokai-pro",
    },
  },
}
