return {
  -- Free Ctrl+F / Ctrl+B for the PyCharm keymap (Find / Go to Declaration).
  -- Noice otherwise grabs them to scroll LSP hover docs.
  {
    "folke/noice.nvim",
    keys = {
      { "<c-f>", false, mode = { "i", "n", "s" } },
      { "<c-b>", false, mode = { "i", "n", "s" } },
    },
    -- Show the output of :!command (e.g. :!git branch) in a window that stays
    -- open until you press q or Esc (or click away). Noice otherwise drops it.
    opts = function(_, opts)
      opts.routes = opts.routes or {}
      table.insert(opts.routes, 1, {
        filter = { event = "msg_show", kind = { "shell_out", "shell_err" } },
        view = "shell_output",
      })
      opts.views = vim.tbl_deep_extend("force", opts.views or {}, {
        shell_output = {
          view = "popup",
          enter = true, -- put the cursor in the window
          close = { keys = { "q", "<Esc>" }, events = { "BufLeave" } },
          border = { text = { top = " Output (q to close) " } },
          win_options = { wrap = true },
        },
      })
    end,
  },
}
