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
