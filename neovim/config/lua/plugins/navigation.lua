return {
  -- Configure Neo-tree to show hidden files (.env, .ai.md) and Git status clearly
  {
    "nvim-neo-tree/neo-tree.nvim",
    opts = {
      -- Only file names: no size / type / date columns when the tree is wide
      default_component_configs = {
        file_size = { enabled = false },
        type = { enabled = false },
        last_modified = { enabled = false },
        created = { enabled = false },
      },
      -- New (untracked) files in green, like PyCharm. The theme makes them grey and
      -- resets the color when the tree loads, so set it each time the tree opens.
      event_handlers = {
        {
          event = "neo_tree_buffer_enter",
          handler = function()
            vim.api.nvim_set_hl(0, "NeoTreeGitUntracked", { fg = "#a9dc76" })
          end,
        },
      },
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
