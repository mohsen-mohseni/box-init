local map = vim.keymap.set

-- ============================================================
-- PyCharm-like Code Navigation & Call Hierarchy
-- ============================================================

-- Show usages with LazyVim's picker when available, else the quickfix list
local function show_references()
  if _G.Snacks and Snacks.picker then
    Snacks.picker.lsp_references()
  else
    vim.lsp.buf.references()
  end
end

-- PyCharm-style "smart" jump:
--   on a usage      -> go to its definition
--   on a definition -> show its usages (references)
local function definition_or_references()
  local bufnr = vim.api.nvim_get_current_buf()
  local clients = vim.lsp.get_clients({ bufnr = bufnr, method = "textDocument/definition" })
  if #clients == 0 then
    return
  end
  local params = vim.lsp.util.make_position_params(0, clients[1].offset_encoding)
  local uri, line = params.textDocument.uri, params.position.line

  vim.lsp.buf_request_all(bufnr, "textDocument/definition", params, function(results)
    for _, res in pairs(results) do
      local locs = res.result or {}
      if locs.uri or locs.targetUri then
        locs = { locs } -- single Location / LocationLink
      end
      for _, loc in ipairs(locs) do
        local r = loc.targetSelectionRange or loc.range
        if (loc.uri or loc.targetUri) == uri and r and line >= r.start.line and line <= r["end"].line then
          vim.schedule(show_references)
          return
        end
      end
    end
    vim.schedule(vim.lsp.buf.definition)
  end)
end

-- Ctrl + Left Click -> definition, or usages when clicking the definition itself
map("n", "<C-LeftMouse>", function()
  local pos = vim.fn.getmousepos()
  if pos.winid == 0 or pos.line == 0 then
    return
  end
  vim.api.nvim_set_current_win(pos.winid)
  vim.api.nvim_win_set_cursor(pos.winid, { pos.line, math.max(pos.column - 1, 0) })
  definition_or_references()
end, { desc = "Go to Definition / Show Usages (Mouse)", silent = true })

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

-- PyCharm's Call Hierarchy key (Ctrl + Alt + H) -> incoming calls
map("n", "<C-A-h>", function()
  vim.lsp.buf.incoming_calls()
end, { desc = "Call Hierarchy: Incoming Calls" })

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
