local map = vim.keymap.set

-- ============================================================
-- PyCharm-like Code Navigation & Call Hierarchy
-- ============================================================

-- Ctrl + Left Click -> Jump to Definition (just like PyCharm)
map("n", "<C-LeftMouse>", "<LeftMouse><cmd>lua vim.lsp.buf.definition()<CR>", {
  desc = "Go to Definition (Mouse)",
  silent = true,
})

-- Call Hierarchy (Incoming & Outgoing calls for Django models/services)
map("n", "<leader>ci", function()
  vim.lsp.buf.incoming_calls()
end, { desc = "Call Hierarchy: Incoming Calls" })

map("n", "<leader>co", function()
  vim.lsp.buf.outgoing_calls()
end, { desc = "Call Hierarchy: Outgoing Calls" })

-- ============================================================
-- Git Diff Review (Diffview)
-- ============================================================
map("n", "<leader>gd", "<cmd>DiffviewOpen<cr>", { desc = "Git Diffview: Working Tree" })
map("n", "<leader>gh", "<cmd>DiffviewFileHistory %<cr>", { desc = "Git Diffview: Current File History" })
map("n", "<leader>gH", "<cmd>DiffviewFileHistory<cr>", { desc = "Git Diffview: Branch Commit History" })
map("n", "<leader>gq", "<cmd>DiffviewClose<cr>", { desc = "Git Diffview: Close" })

-- ============================================================
-- Debugging Shortcuts (PyCharm-aligned)
-- ============================================================
map("n", "<F9>", function()
  require("dap").toggle_breakpoint()
end, { desc = "Debug: Toggle Breakpoint" })

map("n", "<F10>", function()
  require("dap").step_over()
end, { desc = "Debug: Step Over" })

map("n", "<F11>", function()
  require("dap").step_into()
end, { desc = "Debug: Step Into" })
