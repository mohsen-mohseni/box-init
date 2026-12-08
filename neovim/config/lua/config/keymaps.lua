local map = vim.keymap.set

-- ============================================================
-- PyCharm-like Code Navigation & Call Hierarchy
-- ============================================================

-- Ctrl + Left Click -> Jump to Definition (just like PyCharm)
map("n", "<C-LeftMouse>", "<LeftMouse><cmd>lua vim.lsp.buf.definition()<CR>", {
  desc = "Go to Definition (Mouse)",
  silent = true,
})

-- Navigate Back / Forward through the jump list (like PyCharm)
-- Ctrl+Alt+Left/Right is PyCharm's binding; Alt+Left/Right is a fallback for
-- desktops (e.g. GNOME) that use Ctrl+Alt+Arrows to switch workspaces.
map("n", "<C-A-Left>", "<C-o>", { desc = "Navigate Back" })
map("n", "<C-A-Right>", "<C-i>", { desc = "Navigate Forward" })
map("n", "<A-Left>", "<C-o>", { desc = "Navigate Back" })
map("n", "<A-Right>", "<C-i>", { desc = "Navigate Forward" })

-- Shift + Left/Right -> Navigate Back / Forward (normal mode only)
map("n", "<S-Left>", "<C-o>", { desc = "Navigate Back" })
map("n", "<S-Right>", "<C-i>", { desc = "Navigate Forward" })

-- Mouse side buttons (Back / Forward)
map("n", "<X1Mouse>", "<C-o>", { desc = "Navigate Back (Mouse)" })
map("n", "<X2Mouse>", "<C-i>", { desc = "Navigate Forward (Mouse)" })

-- ============================================================
-- PyCharm-like Search
-- Ctrl+Shift+<key> needs a terminal that reports it separately from
-- Ctrl+<key> (Ghostty, kitty, WezTerm). The <leader> keys always work.
-- ============================================================
map({ "n", "i" }, "<C-S-e>", function()
  LazyVim.pick("files")()
end, { desc = "Search Files" })

map({ "n", "i" }, "<C-S-f>", function()
  LazyVim.pick("live_grep")()
end, { desc = "Search in Files (Grep)" })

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
