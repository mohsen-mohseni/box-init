-- ============================================================
-- PyCharm keymap: "Default for GNOME" + personal customizations
-- (GNOME copy 1 Proper Redo)
--
-- Terminal notes:
--   * Ctrl+Shift+<key>, Ctrl+Alt+<digit> and Shift+Enter only reach Neovim
--     in terminals that speak the kitty keyboard protocol (Ghostty, kitty,
--     WezTerm). The ghostty/ module frees these keys for Neovim.
--   * Shift+Alt+<digit> is received as Alt+<shifted symbol> on a US layout
--     (Shift+Alt+7 -> <M-&>), so both forms are mapped.
-- ============================================================

local map = vim.keymap.set

local function pick(source, opts)
  return function()
    Snacks.picker[source](opts)
  end
end

local function dap(fn)
  return function()
    require("dap")[fn]()
  end
end

-- Show usages with Snacks picker when available, else the quickfix list
local function show_references()
  if _G.Snacks and Snacks.picker then
    Snacks.picker.lsp_references()
  else
    vim.lsp.buf.references()
  end
end

-- PyCharm "Go to Declaration or Usages":
--   on a usage      -> go to its definition
--   on a definition -> show its usages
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

-- ============================================================
-- Navigation
-- ============================================================

-- Ctrl+B / Ctrl+Click: Go to Declaration or Usages
map("n", "<C-b>", definition_or_references, { desc = "Go to Declaration or Usages" })
map("n", "<C-LeftMouse>", function()
  local pos = vim.fn.getmousepos()
  if pos.winid == 0 or pos.line == 0 then
    return
  end
  vim.api.nvim_set_current_win(pos.winid)
  vim.api.nvim_win_set_cursor(pos.winid, { pos.line, math.max(pos.column - 1, 0) })
  definition_or_references()
end, { desc = "Go to Declaration or Usages (Mouse)", silent = true })

-- Ctrl+Alt+B: Implementation, Ctrl+Shift+B: Type Declaration
map("n", "<C-A-b>", vim.lsp.buf.implementation, { desc = "Go to Implementation" })
map("n", "<C-S-b>", vim.lsp.buf.type_definition, { desc = "Go to Type Declaration" })

-- Shift + mouse wheel: scroll horizontally (Neovim's default is a page up/down)
map({ "n", "i", "v" }, "<S-ScrollWheelUp>", "<ScrollWheelLeft>", { desc = "Scroll Left" })
map({ "n", "i", "v" }, "<S-ScrollWheelDown>", "<ScrollWheelRight>", { desc = "Scroll Right" })

-- Shift+Alt+Left/Right and mouse Back/Forward buttons: Navigate Back / Forward
map("n", "<M-S-Left>", "<C-o>", { desc = "Navigate Back" })
map("n", "<M-S-Right>", "<C-i>", { desc = "Navigate Forward" })
map("n", "<X1Mouse>", "<C-o>", { desc = "Navigate Back (Mouse)" })
map("n", "<X2Mouse>", "<C-i>", { desc = "Navigate Forward (Mouse)" })

-- Usages: Shift+Alt+7 (Find Usages), Ctrl+Alt+7 (Show Usages)
map("n", "<M-&>", show_references, { desc = "Find Usages" })
map("n", "<M-S-7>", show_references, { desc = "Find Usages" })
map("n", "<C-A-7>", show_references, { desc = "Show Usages" })

-- Ctrl+Alt+H: Call Hierarchy (incoming calls)
map("n", "<C-A-h>", vim.lsp.buf.incoming_calls, { desc = "Call Hierarchy: Incoming Calls" })
map("n", "<leader>ci", vim.lsp.buf.incoming_calls, { desc = "Call Hierarchy: Incoming Calls" })
-- (<leader>co is LazyVim's "Organize Imports" in Python buffers)
map("n", "<leader>cO", vim.lsp.buf.outgoing_calls, { desc = "Call Hierarchy: Outgoing Calls" })

-- Ctrl+Q: Quick Documentation, Ctrl+P: Parameter Info
map("n", "<C-q>", vim.lsp.buf.hover, { desc = "Quick Documentation" })
map("n", "<C-p>", vim.lsp.buf.signature_help, { desc = "Parameter Info" })

-- F2 / Shift+F2: Next / Previous Error
map("n", "<F2>", function()
  vim.diagnostic.jump({ count = 1, severity = vim.diagnostic.severity.ERROR, float = true })
end, { desc = "Next Error" })
map("n", "<S-F2>", function()
  vim.diagnostic.jump({ count = -1, severity = vim.diagnostic.severity.ERROR, float = true })
end, { desc = "Previous Error" })

-- Shift+Alt+Down/Up: Next / Previous Occurrence (search results list)
local function occurrence(dir)
  return function()
    if require("trouble").is_open() then
      require("trouble")[dir]({ skip_groups = true, jump = true })
    else
      pcall(vim.cmd[dir == "next" and "cnext" or "cprev"])
    end
  end
end
map("n", "<M-S-Down>", occurrence("next"), { desc = "Next Occurrence" })
map("n", "<M-S-Up>", occurrence("prev"), { desc = "Previous Occurrence" })

-- Ctrl+G: Go to Line (type the number, then Enter)
map("n", "<C-g>", ":", { desc = "Go to Line" })

-- ============================================================
-- Search
-- ============================================================
map({ "n", "i" }, "<C-S-n>", function()
  LazyVim.pick("files")()
end, { desc = "Go to File" })
map("n", "<C-n>", pick("lsp_workspace_symbols", { filter = { default = { "Class" }, python = { "Class" } } }), {
  desc = "Go to Class",
})
map("n", "<C-S-A-n>", pick("lsp_workspace_symbols", { filter = LazyVim.config.kind_filter }), {
  desc = "Go to Symbol",
})
map("n", "<C-F12>", pick("lsp_symbols", { filter = LazyVim.config.kind_filter }), { desc = "File Structure" })
map({ "n", "i" }, "<C-S-a>", pick("commands"), { desc = "Find Action" })
map({ "n", "i" }, "<C-e>", pick("recent"), { desc = "Recent Files" })
map({ "n", "i" }, "<C-S-e>", pick("jumps"), { desc = "Recent Locations" })

-- Ctrl+F / Ctrl+R: Find / Replace in file, F3 / Shift+F3: next / previous match
map("n", "<C-f>", "/", { desc = "Find" })
map("n", "<C-r>", function()
  require("grug-far").open({ prefills = { paths = vim.fn.expand("%") } })
end, { desc = "Replace in File" })
map("n", "<F3>", "n", { desc = "Find Next" })
map("n", "<S-F3>", "N", { desc = "Find Previous" })

-- While typing in the Ctrl+F (/) search box: Down/Up jump to the next /
-- previous match, like PyCharm's find bar. Elsewhere they keep their usual
-- job (command history).
local function in_search()
  local t = vim.fn.getcmdtype()
  return t == "/" or t == "?"
end
map("c", "<Down>", function()
  return in_search() and "<C-g>" or "<Down>"
end, { expr = true, desc = "Next match while searching" })
map("c", "<Up>", function()
  return in_search() and "<C-t>" or "<Up>"
end, { expr = true, desc = "Previous match while searching" })

-- Ctrl+Shift+F / Ctrl+Shift+R: Find / Replace in project
-- Uses ripgrep when available (detected once at startup in options.lua),
-- else git grep inside a Git repo, else grep into the quickfix list.
local function find_in_files()
  if vim.g.search_tools.rg then
    LazyVim.pick("live_grep")()
  elseif vim.fs.root(0, ".git") then
    Snacks.picker.git_grep()
  else
    vim.ui.input({ prompt = "Find in files: " }, function(text)
      if text and text ~= "" then
        vim.cmd("silent grep! " .. vim.fn.shellescape(text))
        vim.cmd("copen")
      end
    end)
  end
end
map({ "n", "i" }, "<C-S-f>", find_in_files, { desc = "Find in Files" })
map("n", "<leader>/", find_in_files, { desc = "Find in Files" })
map({ "n", "i" }, "<C-S-r>", function()
  require("grug-far").open()
end, { desc = "Replace in Files" })

-- ============================================================
-- Editing
-- ============================================================

-- Undo: Ctrl+Z, Alt+Backspace | Redo: Ctrl+Shift+Z, Shift+Alt+Backspace, Ctrl+Y
for _, key in ipairs({ "<C-z>", "<M-BS>" }) do
  map("n", key, "u", { desc = "Undo" })
  map("i", key, "<C-o>u", { desc = "Undo" })
end
for _, key in ipairs({ "<C-S-z>", "<M-S-BS>", "<C-y>" }) do
  map("n", key, "<C-r>", { desc = "Redo" })
  map("i", key, "<C-o><C-r>", { desc = "Redo" })
end

-- Ctrl+S: Format current file (if format-on-save is on) and Save All.
-- Autosave (config/autocmds.lua) doesn't format, so this is where formatting happens.
map({ "n", "i", "x", "s" }, "<C-s>", function()
  if LazyVim.format.enabled() then
    LazyVim.format.format()
  end
  vim.cmd("wall")
  vim.cmd("stopinsert")
end, { desc = "Format & Save All" })

-- Ctrl+Shift+C: Copy selection (or current line) to the system clipboard.
-- Ghostty only copies its own selection; with the mouse enabled, selections
-- belong to Neovim, so the key reaches Neovim. Over SSH this uses OSC 52.
-- Ctrl+Shift+V is handled by the terminal (pastes the system clipboard).
map("x", "<C-S-c>", '"+y', { desc = "Copy to Clipboard" })
map("n", "<C-S-c>", '"+yy', { desc = "Copy Line to Clipboard" })

-- Delete word by word, like PyCharm: each press stops at `/`, `.`, `_`-words,
-- spaces, so "path/to/settings.py" goes "py", ".", "settings", "/", ...
--   Ctrl+Backspace (and Ctrl+W): the word before the cursor
--   Ctrl+Delete: the word after the cursor
-- Works while typing, in the `:` line and in search boxes (pickers).
local function word_after(text)
  -- the next word-sized piece: spaces + a word, spaces + punctuation, or spaces
  return text:match("^%s*[%w_]+") or text:match("^%s*[^%w_%s]+") or text:match("^%s+") or ""
end
map("i", "<C-BS>", "<C-w>", { desc = "Delete Word Before" })
map("i", "<C-h>", "<C-w>", { desc = "Delete Word Before" }) -- what some terminals send for Ctrl+Backspace
map("c", "<C-BS>", "<C-w>", { desc = "Delete Word Before" })
map("c", "<C-h>", "<C-w>", { desc = "Delete Word Before" })
map("i", "<C-Del>", function()
  local line, col = vim.api.nvim_get_current_line(), vim.api.nvim_win_get_cursor(0)[2]
  local piece = word_after(line:sub(col + 1))
  if piece == "" then
    return "<Del>" -- end of line: join the next line, like Delete
  end
  return "<C-g>u" .. ("<Del>"):rep(vim.fn.strchars(piece))
end, { expr = true, desc = "Delete Word After" })
map("c", "<C-Del>", function()
  local line, pos = vim.fn.getcmdline(), vim.fn.getcmdpos()
  local piece = word_after(line:sub(pos))
  vim.fn.setcmdline(line:sub(1, pos - 1) .. line:sub(pos + #piece), pos)
end, { desc = "Delete Word After" })

-- Ctrl+/ : Comment line / selection (terminals send Ctrl+/ as Ctrl+_)
for _, key in ipairs({ "<C-/>", "<C-_>" }) do
  map({ "n", "i" }, key, function()
    vim.cmd.normal("gcc")
  end, { desc = "Comment Line" })
  map("x", key, "gc", { remap = true, desc = "Comment Selection" })
end

-- Ctrl+D: Duplicate line / selection
map({ "n", "i" }, "<C-d>", "<cmd>t.<cr>", { desc = "Duplicate Line" })
map("x", "<C-d>", ":t'><cr>gv", { desc = "Duplicate Selection", silent = true })

-- Ctrl+Shift+J: Join Lines, Shift+Enter: Start New Line
map({ "n", "x" }, "<C-S-j>", "J", { desc = "Join Lines" })
map("i", "<S-CR>", "<C-o>o", { desc = "Start New Line" })
map("n", "<S-CR>", "o", { desc = "Start New Line" })

-- Alt+Enter: Show Context Actions, Shift+F6: Rename
map({ "n", "i", "x" }, "<M-CR>", vim.lsp.buf.code_action, { desc = "Show Context Actions" })
map("n", "<S-F6>", vim.lsp.buf.rename, { desc = "Rename" })

-- Ctrl+Alt+L: Reformat Code, Ctrl+Alt+O: Optimize Imports
map({ "n", "x" }, "<C-A-l>", function()
  LazyVim.format({ force = true })
end, { desc = "Reformat Code" })
map("n", "<C-A-o>", function()
  LazyVim.lsp.action["source.organizeImports"]()
end, { desc = "Optimize Imports" })

-- ============================================================
-- Tabs & Tool Windows
-- ============================================================

-- Alt+Left/Right: Previous / Next Tab, Ctrl+F4: Close Tab
map("n", "<M-Left>", "<cmd>BufferLineCyclePrev<cr>", { desc = "Previous Tab" })
map("n", "<M-Right>", "<cmd>BufferLineCycleNext<cr>", { desc = "Next Tab" })
map("n", "<C-F4>", function()
  Snacks.bufdelete()
end, { desc = "Close Tab" })

-- Alt+1: Project, Shift+Alt+1 / Alt+F1: Select In (reveal current file)
map("n", "<M-1>", function()
  require("neo-tree.command").execute({ toggle = true, dir = LazyVim.root() })
end, { desc = "Project Tool Window" })
for _, key in ipairs({ "<M-!>", "<M-S-1>", "<M-F1>" }) do
  map("n", key, function()
    require("neo-tree.command").execute({ reveal = true, dir = LazyVim.root() })
  end, { desc = "Select In Project View" })
end

-- Alt+F12: Terminal (toggle from inside the terminal too)
map({ "n", "t" }, "<M-F12>", function()
  Snacks.terminal(nil, { cwd = LazyVim.root() })
end, { desc = "Terminal" })

-- Alt+5: Debug, Alt+6: Problems, Alt+9: Git
map("n", "<M-5>", function()
  require("dapui").toggle()
end, { desc = "Debug Tool Window" })
map("n", "<M-6>", "<cmd>Trouble diagnostics toggle<cr>", { desc = "Problems Tool Window" })
map("n", "<M-9>", function()
  Snacks.lazygit({ cwd = LazyVim.root() })
end, { desc = "Git Tool Window" })

-- ============================================================
-- No split windows (use Ghostty splits instead). Diffview still uses its
-- own side-by-side layout. Ctrl+W o / Ctrl+W q still close extra windows.
-- ============================================================
for _, key in ipairs({ "<leader>-", "<leader>|" }) do
  pcall(vim.keymap.del, "n", key)
end
for _, key in ipairs({ "s", "S", "v", "n", "^", "<C-s>", "<C-v>", "<C-n>", "<C-^>" }) do
  map("n", "<C-w>" .. key, "<Nop>", { desc = "which_key_ignore" })
end

-- ============================================================
-- Git Diff Review (Diffview)
-- ============================================================
-- Only one Diffview at a time: opening a new one closes any that is already
-- open (each Diffview lives in its own tab, and closing one used to reveal
-- an older one underneath).
local function diffview_close_all()
  local ok, lib = pcall(require, "diffview.lib")
  if not ok then
    return
  end
  for _, view in ipairs(vim.list_slice(lib.views)) do
    view:close()
    lib.dispose_view(view)
  end
end

-- Files you look at in a Diffview open as normal buffers. When the Diffview
-- closes, close the ones it opened again (files you already had open, or
-- with unsaved changes, stay).
local buffers_before_diffview = nil

local function listed_buffers()
  local set = {}
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buflisted then
      set[buf] = true
    end
  end
  return set
end

vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("diffview_cleanup", { clear = true }),
  pattern = "DiffviewViewClosed",
  callback = function()
    local before = buffers_before_diffview
    if not before then
      return
    end
    vim.schedule(function()
      local ok, lib = pcall(require, "diffview.lib")
      if ok and #lib.views > 0 then
        return -- another Diffview is still open
      end
      buffers_before_diffview = nil
      for buf in pairs(listed_buffers()) do
        if not before[buf] and not vim.bo[buf].modified and vim.fn.bufwinid(buf) == -1 then
          pcall(vim.api.nvim_buf_delete, buf, {})
        end
      end
    end)
  end,
})

local function diffview(cmd)
  return function()
    diffview_close_all()
    buffers_before_diffview = listed_buffers()
    vim.cmd(cmd)
  end
end

map("n", "<leader>gd", diffview("DiffviewOpen"), { desc = "Git Diffview: Working Tree" })
map("n", "<leader>gh", diffview("DiffviewFileHistory %"), { desc = "Git Diffview: Current File History" })
map("n", "<leader>gH", diffview("DiffviewFileHistory"), { desc = "Git Diffview: Branch Commit History" })
map("n", "<leader>gq", diffview_close_all, { desc = "Git Diffview: Close all" })

-- ============================================================
-- Run & Debug
-- ============================================================

-- Shift+F10: Run current Python file
map("n", "<S-F10>", function()
  vim.cmd("wall")
  Snacks.terminal("python3 " .. vim.fn.shellescape(vim.fn.expand("%:p")), {
    cwd = LazyVim.root(),
    auto_close = false,
  })
end, { desc = "Run Current File" })

map("n", "<C-F8>", dap("toggle_breakpoint"), { desc = "Toggle Line Breakpoint" })
map("n", "<S-F9>", dap("continue"), { desc = "Debug" })
map("n", "<F9>", dap("continue"), { desc = "Resume Program" })
map("n", "<F8>", dap("step_over"), { desc = "Step Over" })
map("n", "<F7>", dap("step_into"), { desc = "Step Into" })
map("n", "<S-F8>", dap("step_out"), { desc = "Step Out" })
map("n", "<C-F2>", dap("terminate"), { desc = "Stop" })
for _, key in ipairs({ "<M-(>", "<M-S-9>" }) do
  map("n", key, dap("run_to_cursor"), { desc = "Run to Cursor" })
end
for _, key in ipairs({ "<M-*>", "<M-S-8>" }) do
  map({ "n", "x" }, key, function()
    require("dapui").eval()
  end, { desc = "Evaluate Expression" })
end
