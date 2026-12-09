local opt = vim.opt

-- Clean IDE appearance & readability
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.scrolloff = 10
opt.sidescrolloff = 8
opt.wrap = false
opt.termguicolors = true

-- Full mouse support (enables Ctrl+Click navigation in modern terminals)
opt.mouse = "a"

-- Python standard indentation (PEP 8)
opt.tabstop = 4
opt.shiftwidth = 4
opt.expandtab = true
opt.smartindent = true

-- Persistent undo history across sessions
opt.undofile = true
opt.undolevels = 10000

-- Faster LSP and Git gutter updates
opt.updatetime = 200

-- Over SSH, send copies to the local machine's clipboard with OSC 52
-- (Ghostty allows clipboard writes by default). Pasting from "+ returns the
-- last yank instead of asking the terminal, which would show a permission
-- prompt; use Ctrl+Shift+V to paste from the local clipboard.
if vim.env.SSH_CONNECTION or vim.env.SSH_TTY then
  local osc52 = require("vim.ui.clipboard.osc52")
  local function last_yank()
    return { vim.split(vim.fn.getreg('"'), "\n"), vim.fn.getregtype('"') }
  end
  vim.g.clipboard = {
    name = "OSC 52",
    copy = { ["+"] = osc52.copy("+"), ["*"] = osc52.copy("*") },
    paste = { ["+"] = last_yank, ["*"] = last_yank },
  }
end
