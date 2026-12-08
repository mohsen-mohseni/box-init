return {
  -- Free Ctrl+F / Ctrl+B for the PyCharm keymap (Find / Go to Declaration).
  -- Noice otherwise grabs them to scroll LSP hover docs.
  {
    "folke/noice.nvim",
    keys = {
      { "<c-f>", false, mode = { "i", "n", "s" } },
      { "<c-b>", false, mode = { "i", "n", "s" } },
    },
  },
}
