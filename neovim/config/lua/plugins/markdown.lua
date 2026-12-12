-- ============================================================
-- Markdown preview in a browser (like PyCharm's preview pane)
--
-- Space -> c -> p starts / stops a live preview: a rendered page that
-- updates as you type and follows your scrolling.
--
-- The preview server listens on 127.0.0.1:8090 on the machine running
-- Neovim. Over SSH, forward that port to your laptop once (see
-- neovim/docs/browser-preview.md), then open the URL Neovim shows (it is also copied to
-- your clipboard).
-- ============================================================

local PORT = "8090"

-- Called by markdown-preview.nvim with the page URL instead of opening a
-- browser on the server
function _G.box_init_markdown_preview_open(url)
  if not (vim.env.SSH_CONNECTION or vim.env.SSH_TTY) and vim.ui.open then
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
    config = function()
      vim.cmd([[do FileType]])
    end,
  },
}
