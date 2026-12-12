-- ============================================================
-- Table width
-- Tables narrower than the window are stretched to the full window width,
-- sharing the extra space between columns, so tables line up with each
-- other. Tables wider than the window are left to render-markdown, which
-- wraps their cells to fit.
-- ============================================================

local PADDING = 1 -- must match pipe_table.padding below

local function cell_text_width(node, buf)
  local ok, text = pcall(vim.treesitter.get_node_text, node, buf)
  if not ok then
    return 0
  end
  text = vim.trim(text):gsub("`", ""):gsub("%*%*", "")
  return vim.fn.strdisplaywidth(text)
end

local function row_cells(row)
  local cells = {}
  for child in row:iter_children() do
    if child:type() == "pipe_table_cell" then
      cells[#cells + 1] = child
    end
  end
  return cells
end

-- Target content width per column, or nil when the table should be left alone
local cache = {}
local function column_targets(tbl, buf)
  local win = vim.api.nvim_get_current_win()
  local info = vim.fn.getwininfo(win)[1]
  local budget = vim.api.nvim_win_get_width(win) - (info and info.textoff or 0)
  local key = table.concat({ buf, vim.b[buf].changedtick, tbl:id(), budget }, ":")
  if cache[key] ~= nil then
    return cache[key] or nil
  end

  local natural = {} ---@type integer[]
  for row in tbl:iter_children() do
    local kind = row:type()
    if kind == "pipe_table_header" or kind == "pipe_table_row" then
      for i, cell in ipairs(row_cells(row)) do
        natural[i] = math.max(natural[i] or 0, cell_text_width(cell, buf))
      end
    end
  end

  local ncols = #natural
  local targets = false
  if ncols > 0 then
    local available = budget - (ncols + 1) - 2 * PADDING * ncols
    local used = 0
    for _, w in ipairs(natural) do
      used = used + w
    end
    if used < available then
      -- water-fill: equal shares, but never narrower than the content
      targets = {}
      local locked, free, rest = {}, ncols, available
      local changed = true
      while changed and free > 0 do
        changed = false
        local share = math.floor(rest / free)
        for i, w in ipairs(natural) do
          if not locked[i] and w > share then
            locked[i], targets[i] = true, w
            rest, free, changed = rest - w, free - 1, true
          end
        end
      end
      local share = free > 0 and math.floor(rest / free) or 0
      local leftover = rest - share * free
      for i = 1, ncols do
        if not locked[i] then
          targets[i] = share + (leftover > 0 and 1 or 0)
          leftover = leftover - 1
        end
      end
    end
  end

  if vim.tbl_count(cache) > 200 then
    cache = {}
  end
  cache[key] = targets
  return targets or nil
end

local function cell_offset(ctx)
  local cell = ctx.node
  local row = cell:parent()
  local tbl = row and row:parent()
  if not tbl or tbl:type() ~= "pipe_table" then
    return 0
  end
  local buf = vim.api.nvim_get_current_buf()
  local targets = column_targets(tbl, buf)
  if not targets then
    return 0
  end
  for i, c in ipairs(row_cells(row)) do
    if c:equal(cell) then
      return math.max(0, (targets[i] or 0) - cell_text_width(cell, buf))
    end
  end
  return 0
end

return {
  -- Formatted Markdown view inside Neovim (headings, tables, code blocks,
  -- lists, links). Works over SSH; no browser needed.
  -- The line under the cursor shows raw Markdown so you can still edit it.
  -- Toggle preview / code: Space -> u -> m
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    opts = {
      code = {
        sign = false,
        width = "block",
        right_pad = 1,
      },
      heading = {
        sign = false,
      },
      pipe_table = {
        padding = PADDING,
        cell_offset = cell_offset,
      },
    },
    config = function(_, opts)
      require("render-markdown").setup(opts)
      Snacks.toggle({
        name = "Render Markdown",
        get = require("render-markdown").get,
        set = require("render-markdown").set,
      }):map("<leader>um")
    end,
  },
}
