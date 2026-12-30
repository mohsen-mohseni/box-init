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
-- Space -> c -> p in an HTML file serves the file's folder on 127.0.0.1
-- (so its CSS/JS/images load) and shows the URL.
-- Over SSH it uses port 8091: forward it like 8090 for the Markdown preview.
-- Run locally (no SSH), it uses any free port (the laptop's 8091 is usually
-- taken by that same SSH tunnel) and opens the browser itself.
-- The page doesn't reload by itself: refresh the browser (F5) after saving.
-- ============================================================

local html = { job = nil, dir = nil }

local function html_port()
  if vim.env.SSH_CONNECTION or vim.env.SSH_TTY then
    return 8091
  end
  local tcp = vim.uv.new_tcp() -- a free local port, chosen by the system
  tcp:bind("127.0.0.1", 0)
  local port = tcp:getsockname().port
  tcp:close()
  return port
end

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
  local port = html_port()
  local url = ("http://localhost:%d/%s"):format(port, vim.uri_encode(vim.fn.fnamemodify(file, ":t")))

  -- Same folder already served: Space c p stops the preview
  if html.job and html.dir == dir then
    html_stop()
    return vim.notify("Stopped", vim.log.levels.INFO, { title = "HTML Preview" })
  end

  html_stop()
  vim.cmd("silent! update")
  local job
  job = vim.fn.jobstart(
    { "python3", "-m", "http.server", tostring(port), "--bind", "127.0.0.1", "--directory", dir },
    {
      on_exit = function(_, code)
        if html.job == job then
          html.job, html.dir = nil, nil
          if code ~= 0 and code ~= 143 then
            vim.schedule(function()
              vim.notify("Server stopped (is port " .. port .. " in use?)", vim.log.levels.ERROR, { title = "HTML Preview" })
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

-- ============================================================
-- Diffview: show changes made outside Neovim (another terminal, an AI tool)
-- Diffview only refreshes when you save inside Neovim or the git index changes.
-- While a Diffview is open, check `git status` every 1.5 s; when a file was
-- added, removed or edited, reload the buffers and refresh the view.
-- ============================================================

local diff_watch = { timer = nil, busy = false, sig = {} }

local function diff_watch_tick()
  if diff_watch.busy then
    return
  end
  local ok, lib = pcall(require, "diffview.lib")
  local view = ok and lib.get_current_view() or nil
  -- only the working-tree view (Space g d), not file history
  if not (view and view.update_files and view.adapter and view.left and view.right) then
    return
  end
  local top = view.adapter.ctx.toplevel
  diff_watch.busy = true
  vim.system(
    { "git", "status", "--porcelain=v1", "--untracked-files=all", "-z" },
    { cwd = top, text = true },
    vim.schedule_wrap(function(res)
      diff_watch.busy = false
      if res.code ~= 0 or lib.get_current_view() ~= view then
        return
      end
      -- status lines + size/mtime of each changed file (catches more edits to an
      -- already-modified file, which do not change the status line)
      local parts = { res.stdout or "" }
      for entry in (res.stdout or ""):gmatch("[^%z]+") do
        local path = entry:sub(4)
        local st = vim.uv.fs_stat(top .. "/" .. path)
        if st then
          parts[#parts + 1] = ("%s:%d:%d.%d"):format(path, st.size, st.mtime.sec, st.mtime.nsec)
        end
      end
      local sig = table.concat(parts, "\n")
      local old = diff_watch.sig[view]
      diff_watch.sig[view] = sig
      if old and old ~= sig then
        vim.cmd("silent! checktime")
        view:update_files()
      end
    end)
  )
end

local diff_watch_group = vim.api.nvim_create_augroup("diffview_watch", { clear = true })
vim.api.nvim_create_autocmd("User", {
  group = diff_watch_group,
  pattern = "DiffviewViewOpened",
  callback = function()
    if not diff_watch.timer then
      diff_watch.timer = vim.uv.new_timer()
      diff_watch.timer:start(1500, 1500, vim.schedule_wrap(diff_watch_tick))
    end
  end,
})
vim.api.nvim_create_autocmd("User", {
  group = diff_watch_group,
  pattern = "DiffviewViewClosed",
  callback = function()
    vim.schedule(function()
      local ok, lib = pcall(require, "diffview.lib")
      if ok and #lib.views > 0 then
        return
      end
      if diff_watch.timer then
        diff_watch.timer:stop()
        diff_watch.timer:close()
        diff_watch.timer = nil
      end
      diff_watch.sig = {}
    end)
  end,
})
