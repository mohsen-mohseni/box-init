-- ============================================================
-- File search (Ctrl+Shift+N) and text search (Ctrl+Shift+F) also look in
-- hidden and Git-ignored files (e.g. folders listed in .git/info/exclude),
-- but always skip caches, virtualenvs and build output.
-- Inside the search window: Alt+H toggles hidden files, Alt+I toggles
-- ignored files.
-- Text search matches plain text, like PyCharm (so "search_orders(" works);
-- Alt+R switches to regular expressions.
-- Enter right after typing waits for the results of the full text (see
-- confirm_when_ready), so it never opens a result of a shorter text.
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

-- Enter in a search window: if the results for what you typed are not there
-- yet (text search waits 200 ms after the last key, then runs ripgrep), wait
-- for them first. Otherwise Enter closed the window with nothing, or opened
-- the top result of an older, shorter text (often another file).
local function confirm_when_ready(picker)
  -- leave insert mode first: the picker's own confirm does it too, and that
  -- briefly re-filters the list, which made a fast Enter find no item
  vim.cmd.stopinsert()
  local started = vim.uv.now()
  local function ready()
    local text, input = picker.input:get(), picker.input.filter
    local current = picker.opts.live and input.search or input.pattern
    if current ~= text then
      return false -- the typed text hasn't been sent to the search yet
    end
    if picker.opts.live and not (picker.finder.filter and picker.finder.filter.search == text) then
      return false -- the search for it hasn't started yet
    end
    return not picker:is_active() and vim.fn.mode():sub(1, 1) ~= "i"
  end
  local function try()
    if picker.closed then
      return
    end
    if ready() or vim.uv.now() - started > 3000 then
      picker:action("confirm")
    else
      vim.defer_fn(try, 30)
    end
  end
  vim.defer_fn(try, 30)
end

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
        actions = { confirm_when_ready = confirm_when_ready },
        -- Preview files up to 4 MB (default 1 MB: bigger files, like
        -- treasury/models.py at 1.7 MB, showed the result's raw data instead).
        -- A 1.7 MB file takes about 0.2 s to show, once per file.
        previewers = { file = { max_size = 4 * 1024 * 1024 } },
        win = {
          input = {
            keys = { ["<CR>"] = { "confirm_when_ready", mode = { "n", "i" } } },
          },
        },
        sources = {
          files = with_all_files(),
          grep = with_all_files({ regex = false }),
        },
      },
    },
  },
}
