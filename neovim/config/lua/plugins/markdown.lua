-- ============================================================
-- Markdown preview in a browser (like PyCharm's preview pane)
--
-- Space -> c -> p starts / stops a live preview: a rendered page that
-- updates as you type and follows your scrolling.
--
-- Over SSH, the preview server listens on 127.0.0.1:8090 on the server.
-- Forward that port to your laptop once (see neovim/docs/browser-preview.md),
-- then open the URL Neovim shows (it is also copied to your clipboard).
-- Run locally (no SSH), it uses any free port and opens the browser itself:
-- on the laptop, 8090 is usually taken by that same SSH tunnel.
-- ============================================================

local OVER_SSH = (vim.env.SSH_CONNECTION or vim.env.SSH_TTY) ~= nil

-- A free local port, chosen by the system
local function free_port()
  local tcp = vim.uv.new_tcp()
  tcp:bind("127.0.0.1", 0)
  local port = tcp:getsockname().port
  tcp:close()
  return tostring(port)
end

local PORT = OVER_SSH and "8090" or free_port()

-- Width of the preview page. The plugin's default is a fixed 900px column.
-- Use a percentage of the browser window ("95%") or a fixed size ("1400px").
local PAGE_WIDTH = "95%"

-- Called by markdown-preview.nvim with the page URL instead of opening a
-- browser on the server
function _G.box_init_markdown_preview_open(url)
  if not OVER_SSH and vim.ui.open then
    vim.ui.open(url)
    return
  end
  local local_url = url:gsub("^http://[^/]+", "http://localhost:" .. PORT)
  pcall(vim.fn.setreg, "+", local_url)
  vim.notify("Open in your browser (URL copied):\n" .. local_url, vim.log.levels.INFO, { title = "Markdown Preview" })
end

return {
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    ft = { "markdown" },
    -- Downloads a prebuilt preview server (no Node.js needed). Runs as a
    -- shell command so Lazy waits for the download to finish.
    build = "cd app && ./install.sh",
    init = function()
      vim.g.mkdp_port = PORT
      vim.g.mkdp_open_to_the_world = 0 -- only reachable through localhost
      vim.g.mkdp_auto_close = 0 -- keep the preview when switching to other files
      vim.g.mkdp_combine_preview = 1 -- reuse one browser tab for every Markdown file
      vim.g.mkdp_combine_preview_auto_refresh = 1
      vim.g.mkdp_page_title = "${name}"
      vim.cmd([[
        function! BoxInitMarkdownPreviewOpen(url)
          call v:lua.box_init_markdown_preview_open(a:url)
        endfunction
      ]])
      vim.g.mkdp_browserfunc = "BoxInitMarkdownPreviewOpen"
    end,
    keys = {
      {
        "<leader>cp",
        "<cmd>MarkdownPreviewToggle<cr>",
        ft = "markdown",
        desc = "Markdown Preview (browser)",
      },
    },
    config = function(plugin)
      -- Custom stylesheet = the plugin's own Markdown style + a wider page
      local default_css = plugin.dir .. "/app/_static/markdown.css"
      local css_file = vim.fn.stdpath("cache") .. "/markdown-preview.css"
      local ok, lines = pcall(vim.fn.readfile, default_css)
      if ok then
        table.insert(lines, ("#page-ctn { max-width: %s !important; }"):format(PAGE_WIDTH))
        vim.fn.mkdir(vim.fn.fnamemodify(css_file, ":h"), "p")
        vim.fn.writefile(lines, css_file)
        vim.g.mkdp_markdown_css = css_file
      end
      vim.cmd([[do FileType]])
    end,
  },
}
