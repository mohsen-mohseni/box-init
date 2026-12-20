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

-- ============================================================
-- HTML preview in a browser
-- Space -> c -> p in an HTML file serves the file's folder on
-- 127.0.0.1:8091 (so its CSS/JS/images load) and shows the URL.
-- Over SSH, forward port 8091 like 8090 for the Markdown preview.
-- The page doesn't reload by itself: refresh the browser (F5) after saving.
-- ============================================================

local HTML_PORT = 8091
local html = { job = nil, dir = nil }

local function html_open(url)
  if not (vim.env.SSH_CONNECTION or vim.env.SSH_TTY) and vim.ui.open then
    vim.ui.open(url)
    return
  end
  pcall(vim.fn.setreg, "+", url)
  vim.notify("Open in your browser (URL copied):\n" .. url, vim.log.levels.INFO, { title = "HTML Preview" })
end

local function html_stop()
  if html.job then
    vim.fn.jobstop(html.job)
  end
  html.job, html.dir = nil, nil
end

local function html_toggle()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    return vim.notify("Save the file first", vim.log.levels.WARN, { title = "HTML Preview" })
  end
  local dir = vim.fn.fnamemodify(file, ":h")
  local url = ("http://localhost:%d/%s"):format(HTML_PORT, vim.uri_encode(vim.fn.fnamemodify(file, ":t")))

  -- Same folder already served: Space c p stops the preview
  if html.job and html.dir == dir then
    html_stop()
    return vim.notify("Stopped", vim.log.levels.INFO, { title = "HTML Preview" })
  end

  html_stop()
  vim.cmd("silent! update")
  local job
  job = vim.fn.jobstart(
    { "python3", "-m", "http.server", tostring(HTML_PORT), "--bind", "127.0.0.1", "--directory", dir },
    {
      on_exit = function(_, code)
        if html.job == job then
          html.job, html.dir = nil, nil
          if code ~= 0 and code ~= 143 then
            vim.schedule(function()
              vim.notify("Server stopped (is port " .. HTML_PORT .. " in use?)", vim.log.levels.ERROR, { title = "HTML Preview" })
            end)
          end
        end
      end,
    }
  )
  if job <= 0 then
    return vim.notify("Couldn't start python3", vim.log.levels.ERROR, { title = "HTML Preview" })
  end
  html.job, html.dir = job, dir
  vim.defer_fn(function()
    if html.job == job then
      html_open(url)
    end
  end, 500)
end

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("html_preview", { clear = true }),
  pattern = "html",
  callback = function(ev)
    vim.keymap.set("n", "<leader>cp", html_toggle, { buffer = ev.buf, desc = "HTML Preview (browser)" })
  end,
})

-- ============================================================
-- Diff colors
-- Monokai Pro draws the changed part of a line (DiffText) like normal text
-- and the unchanged part in orange, so diffs read the wrong way round.
-- Use backgrounds only, so syntax colors stay readable:
--   changed line: faint warm  |  changed part: strong amber
--   added line: green         |  deleted line: red  |  filler: dim stripes
-- ============================================================

local function diff_colors()
  local set = vim.api.nvim_set_hl
  set(0, "DiffAdd", { bg = "#34402b" })
  set(0, "DiffChange", { bg = "#3a3431" })
  set(0, "DiffText", { bg = "#6b5326", bold = true })
  set(0, "DiffTextAdd", { link = "DiffText" })
  set(0, "DiffDelete", { fg = "#4f4a4c" }) -- filler stripes where lines are missing
  set(0, "DiffviewDiffAddAsDelete", { bg = "#4a2a33" }) -- deleted lines (old side)
  set(0, "DiffviewDiffDelete", { fg = "#4f4a4c" })
end

diff_colors()
local diff_colors_group = vim.api.nvim_create_augroup("diff_colors", { clear = true })
-- Diffview sets its own colors when it starts and on theme changes; apply ours after it
vim.api.nvim_create_autocmd("ColorScheme", {
  group = diff_colors_group,
  callback = function()
    vim.schedule(diff_colors)
  end,
})
vim.api.nvim_create_autocmd("User", {
  group = diff_colors_group,
  pattern = "DiffviewViewOpened",
  callback = diff_colors,
})
