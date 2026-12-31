local opt = vim.opt

-- Clean IDE appearance & readability
opt.number = true
opt.relativenumber = false -- real line numbers on every line, like PyCharm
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

-- ============================================================
-- Search tools: detected once at startup, best available wins
--   text search: ripgrep (rg) -> git grep (in Git repos) -> grep
--   file search: fd -> rg -> find (Snacks picks this order itself)
-- ============================================================
local has_rg = vim.fn.executable("rg") == 1
local has_fd = vim.fn.executable("fd") == 1 or vim.fn.executable("fdfind") == 1
vim.g.search_tools = { rg = has_rg, fd = has_fd }

if has_rg then
  opt.grepprg = "rg --vimgrep --smart-case --hidden --glob=!.git"
  opt.grepformat = "%f:%l:%c:%m"
else
  opt.grepprg = "grep -rnI --exclude-dir=.git --exclude-dir=.venv --exclude-dir=node_modules $* ."
  opt.grepformat = "%f:%l:%m"
end

if not (has_rg and has_fd) then
  vim.api.nvim_create_autocmd("User", {
    pattern = "VeryLazy",
    once = true,
    callback = function()
      local missing = {}
      if not has_rg then
        table.insert(missing, "ripgrep (rg)")
      end
      if not has_fd then
        table.insert(missing, "fd")
      end
      vim.notify(
        "Not found: " .. table.concat(missing, ", ") .. ". Using slower fallbacks; run neovim/setup.sh to install.",
        vim.log.levels.WARN
      )
    end,
  })
end

-- Diffs: pair old and new lines by their position, not by how similar they
-- look. "linematch" (Neovim's default) can pair a deleted line with an
-- unrelated new line that happens to look alike, e.g. showing
-- "ask_orders = ..." as if it became "bid_orders += ...".
-- Inside a changed line, highlight one span from the first to the last
-- changed character ("inline:simple"). The default, "inline:char", matches
-- single letters across the whole block and highlights meaningless fragments
-- when a line is rewritten.
vim.opt.diffopt = vim.tbl_filter(function(item)
  return not item:match("^linematch") and not item:match("^inline:")
end, vim.split(vim.o.diffopt, ",", { trimempty = true }))
vim.opt.diffopt:append("inline:simple")

-- Speed: no plugin here uses Neovim's Python support (`:python3`), but the
-- first Python file you open makes Neovim look for it (about 30 ms each start).
-- Python code, Pyright, Ruff and the debugger don't need it.
vim.g.loaded_python3_provider = 0
