-- Tree search (`/`): Neo-tree puts the cursor on the first matching *file*, or on
-- the top line when only folders match, so Enter opened a file deep inside or
-- jumped to the top. Pick the best match instead: exact name, then a name that
-- starts with the typed text, then one that contains it; ties go to the item
-- closest to the top folder.
local function best_match(state)
  local tree, text = state.tree, state.search_pattern
  if not (tree and text and text ~= "") then
    return nil
  end
  text = text:lower()
  local best, best_rank
  local function walk(ids)
    for _, id in ipairs(ids) do
      local node = tree:get_node(id)
      if node then
        local name = node.name and node.name:lower()
        if node:get_depth() > 1 and name then
          local rank = name == text and 1 or name:sub(1, #text) == text and 2 or name:find(text, 1, true) and 3
          -- rank first, then the item closest to the top folder
          local score = rank and rank * 1000 + node:get_depth()
          if score and (not best_rank or score < best_rank) then
            best, best_rank = id, score
          end
        end
        if node:has_children() then
          walk(node:get_child_ids())
        end
      end
    end
  end
  local root = tree:get_nodes()[1]
  if root then
    walk({ root:get_id() })
  end
  return best
end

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
        -- While searching, keep the cursor on the best match (see best_match)
        {
          event = "after_render",
          handler = function(state)
            if state.name ~= "filesystem" or not state.search_pattern then
              return
            end
            state.search_moved = false -- new results: back to the best match
            vim.schedule(function() -- after Neo-tree's own "first file" pick
              local hit = best_match(state)
              if hit then
                -- true: the cursor stays in the search box, so typing continues
                require("neo-tree.ui.renderer").focus_node(state, hit, true)
              end
            end)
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
        window = {
          fuzzy_finder_mappings = {
            -- Enter: go to the match; a folder is shown in the full tree
            ["<down>"] = function(state, pad)
              state.search_moved = true
              require("neo-tree.ui.renderer").focus_node(state, nil, true, 1, pad)
            end,
            ["<up>"] = function(state, pad)
              state.search_moved = true
              require("neo-tree.ui.renderer").focus_node(state, nil, true, -1, pad)
            end,
            ["<CR>"] = function(state)
              -- the item picked with Down/Up, otherwise the best match
              local ok, node = pcall(state.tree.get_node, state.tree)
              local hit = state.search_moved and ok and node and node:get_id() or best_match(state)
              vim.cmd("stopinsert")
              vim.api.nvim_win_close(0, true) -- close the search box
              if not hit then
                return
              end
              local fs = require("neo-tree.sources.filesystem")
              local utils = require("neo-tree.utils")
              -- drop Neo-tree's pending search update (it would move the cursor)
              utils.debounce("filesystem_filter", function() end, 1, utils.debounce_strategy.CALL_LAST_ONLY)
              vim.schedule(function()
                fs.reset_search(state, false) -- back to the full tree
                if vim.fn.isdirectory(hit) == 1 then
                  fs.navigate(state, nil, hit, function()
                    pcall(require("neo-tree.ui.renderer").focus_node, state, hit)
                  end)
                else
                  utils.open_file(state, hit)
                  fs.navigate(state, nil, hit)
                end
              end)
            end,
          },
        },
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
