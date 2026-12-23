return {
  {
    "stevearc/conform.nvim",
    opts = require "configs.conform",
  },

  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },

  {
    "nvim-treesitter/nvim-treesitter",
    -- parsers need the tree-sitter CLI, so scripts/bootstrap.lua installs them after Mason
    build = ":TSUpdate",
    opts = { ensure_installed = require("configs.tools").parsers },
  },

  {
    "lewis6991/gitsigns.nvim",
    opts = {
      on_attach = function(bufnr)
        local gs = require "gitsigns"
        local function map(lhs, rhs, desc)
          vim.keymap.set("n", lhs, rhs, { buffer = bufnr, desc = "git " .. desc })
        end
        local function hunk(key, direction)
          return function()
            if vim.wo.diff then
              vim.cmd.normal { key, bang = true }
            else
              gs.nav_hunk(direction)
            end
          end
        end

        map("]c", hunk("]c", "next"), "next hunk")
        map("[c", hunk("[c", "prev"), "previous hunk")
        map("<leader>rh", gs.reset_hunk, "reset hunk")
        map("<leader>ph", gs.preview_hunk, "preview hunk")
        map("<leader>gb", gs.blame_line, "blame line")
        map("<leader>td", gs.preview_hunk_inline, "show deleted lines")
      end,
    },
  },

  -- Go
  {
    "mfussenegger/nvim-dap",
    cmd = { "DapToggleBreakpoint", "DapContinue" },
  },
  {
    "leoluz/nvim-dap-go",
    ft = "go",
    dependencies = "mfussenegger/nvim-dap",
    opts = {},
    keys = {
      { "<leader>dgt", function() require("dap-go").debug_test() end, ft = "go", desc = "debug go test" },
      { "<leader>dgl", function() require("dap-go").debug_last_test() end, ft = "go", desc = "debug last go test" },
    },
  },
  {
    "olexsmir/gopher.nvim",
    ft = "go",
    dependencies = "nvim-treesitter/nvim-treesitter",
    opts = {},
    keys = {
      { "<leader>gsj", "<cmd>GoTagAdd json<CR>", ft = "go", desc = "go add json struct tags" },
      { "<leader>gsy", "<cmd>GoTagAdd yaml<CR>", ft = "go", desc = "go add yaml struct tags" },
    },
  },
}
