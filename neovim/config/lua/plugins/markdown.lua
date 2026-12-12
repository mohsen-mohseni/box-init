return {
  -- Formatted Markdown view inside Neovim (headings, tables, code blocks,
  -- lists, links). Works over SSH; no browser needed.
  -- The line under the cursor shows raw Markdown so you can still edit it.
  -- Toggle formatted / raw view: Space -> u -> m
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
