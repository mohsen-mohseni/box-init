-- ============================================================
-- Autosave (like PyCharm)
-- Saves modified files 1s after you stop editing (in normal mode),
-- when you switch buffers, and when the terminal loses focus.
-- Autosave skips format-on-save so code doesn't move while you work;
-- Ctrl+S still saves and formats.
-- ============================================================

local function can_save(buf)
  return vim.api.nvim_buf_is_valid(buf)
    and vim.bo[buf].modified
    and vim.bo[buf].modifiable
    and not vim.bo[buf].readonly
    and vim.bo[buf].buftype == ""
    and vim.api.nvim_buf_get_name(buf) ~= ""
end

local function save(buf)
  if not can_save(buf) then
    return
  end
  local autoformat = vim.b[buf].autoformat
  vim.b[buf].autoformat = false
  vim.api.nvim_buf_call(buf, function()
    vim.cmd("silent! lockmarks update")
  end)
  vim.b[buf].autoformat = autoformat
end

local timer = assert(vim.uv.new_timer())
local group = vim.api.nvim_create_augroup("autosave", { clear = true })

-- 1s after you stop changing text (normal mode) or leave insert mode
vim.api.nvim_create_autocmd({ "InsertLeave", "TextChanged" }, {
  group = group,
  callback = function(ev)
    timer:stop()
    timer:start(1000, 0, vim.schedule_wrap(function()
      -- don't write while you're typing again
      if not vim.fn.mode():match("^[iR]") then
        save(ev.buf)
      end
    end))
  end,
})

-- Right away when leaving a buffer
vim.api.nvim_create_autocmd("BufLeave", {
  group = group,
  callback = function(ev)
    save(ev.buf)
  end,
})

-- All buffers when switching to another window/app (needs terminal focus events)
vim.api.nvim_create_autocmd({ "FocusLost", "VimSuspend" }, {
  group = group,
  callback = function()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      save(buf)
    end
  end,
})
