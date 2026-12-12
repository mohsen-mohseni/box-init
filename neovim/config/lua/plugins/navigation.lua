return {
  -- Configure Neo-tree to show hidden files (.env, .ai.md) and Git status clearly
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      -- No splits: `s` / `S` open the file in the current window like Enter
      window = {
        mappings = {
          ["s"] = "open",
          ["S"] = "open",
        },
      },
      filesystem = {
        follow_current_file = {
          enabled = true,
        },
        filtered_items = {
          visible = true,
          hide_dotfiles = false,
          hide_gitignored = false,
          never_show = {
            ".git",
            "__pycache__",
            ".pytest_cache",
            ".mypy_cache",
            ".ruff_cache",
          },
        },
      },
    },
  },
}
