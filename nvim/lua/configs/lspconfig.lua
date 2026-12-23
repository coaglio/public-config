require("nvchad.configs.lspconfig").defaults() -- also enables lua_ls

-- extra mappings, on top of NvChad's (gd, gD, <leader>ra, ...)
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("UserLspMappings", { clear = true }),
  callback = function(args)
    local function map(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = args.buf, nowait = true, desc = "LSP " .. desc })
    end

    map("n", "K", function()
      vim.lsp.buf.hover { border = "single" }
    end, "hover")
    map("n", "<leader>ls", function()
      vim.lsp.buf.signature_help { border = "single" }
    end, "signature help")
    map("n", "gi", vim.lsp.buf.implementation, "implementation")
    map("n", "gr", vim.lsp.buf.references, "references")
    map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "code action")
  end,
})

vim.lsp.config("gopls", {
  settings = {
    gopls = {
      completeUnimported = true,
      usePlaceholders = true,
      analyses = { unusedparams = true },
    },
  },
})

vim.lsp.enable "gopls"
