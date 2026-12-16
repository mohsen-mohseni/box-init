-- ============================================================
-- File search (Ctrl+Shift+N) and text search (Ctrl+Shift+F) also look in
-- hidden and Git-ignored files (e.g. folders listed in .git/info/exclude),
-- but always skip caches, virtualenvs and build output.
-- Inside the search window: Alt+H toggles hidden files, Alt+I toggles
-- ignored files.
-- Text search matches plain text, like PyCharm (so "search_orders(" works);
-- Alt+R switches to regular expressions.
-- ============================================================

local exclude = {
  ".git",
  "__pycache__",
  "*.pyc",
  ".venv",
  "venv",
  "node_modules",
  ".mypy_cache",
  ".pytest_cache",
  ".ruff_cache",
  ".tox",
  "*.egg-info",
  "dist",
  "build",
  ".idea",
  ".vscode",
}

local function with_all_files(opts)
  return vim.tbl_extend("force", opts or {}, {
    hidden = true,
    ignored = true,
    exclude = exclude,
  })
end

return {
  {
    "folke/snacks.nvim",
    opts = {
      picker = {
        sources = {
          files = with_all_files(),
          grep = with_all_files({ regex = false }),
        },
      },
    },
  },
}
