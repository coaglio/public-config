-- What scripts/bootstrap.lua installs on a new machine
return {
  mason = { "tree-sitter-cli", "lua-language-server", "stylua" },

  -- built with `go install`, so they need Go on the system
  mason_go = { "gopls", "delve", "gomodifytags" },

  parsers = {
    "lua", "luadoc", "printf", "vim", "vimdoc", "query",
    "markdown", "markdown_inline", -- also used by the LSP hover window
    "go", "gomod", "gosum", "gowork",
    "python", "bash",
  },
}
