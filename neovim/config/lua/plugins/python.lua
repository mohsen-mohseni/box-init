return {
  -- Ensure Python & DevOps LSP/Linter/Debugger tools are auto-installed via Mason
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      vim.list_extend(opts.ensure_installed, {
        "pyright",
        "ruff",
        "debugpy",
        "yaml-language-server",
        "dockerfile-language-server",
        "bash-language-server",
      })
    end,
  },

  -- Configure Pyright for large Django projects & service-layer codebases
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        pyright = {
          settings = {
            python = {
              analysis = {
                autoSearchPaths = true,
                useLibraryCodeForTypes = true,
                diagnosticMode = "openFilesOnly", -- keeps RAM low on large Django repos
                typeCheckingMode = "basic",
              },
            },
          },
        },
        ruff = {
          init_options = {
            settings = {
              logLevel = "error",
            },
          },
        },
      },
    },
  },

  -- Virtualenv selector (auto-detects .venv, poetry, conda, virtualenv)
  {
    "linux-cultist/venv-selector.nvim",
    branch = "regexp",
    cmd = "VenvSelect",
    opts = {
      settings = {
        options = {
          notify_user_on_venv_activation = true,
        },
      },
    },
    keys = {
      { "<leader>cv", "<cmd>VenvSelect<cr>", desc = "Select Python VirtualEnv" },
    },
  },

  -- Django Debug Configuration (manage.py runserver --noreload)
  {
    "mfussenegger/nvim-dap-python",
    config = function()
      local mason_path = vim.fn.stdpath("data") .. "/mason/packages/debugpy/venv/bin/python"
      if vim.fn.filereadable(mason_path) == 1 then
        require("dap-python").setup(mason_path)
      else
        require("dap-python").setup("python3")
      end

      -- Add Django launch profile to nvim-dap
      table.insert(require("dap").configurations.python, {
        type = "python",
        request = "launch",
        name = "Django: Runserver",
        program = "${workspaceFolder}/manage.py",
        args = { "runserver", "--noreload" },
        django = true,
        justMyCode = true,
      })
    end,
  },
}
