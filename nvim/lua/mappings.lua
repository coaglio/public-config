require "nvchad.mappings"

local map = vim.keymap.set

-- move through wrapped lines, unless a count is given
for lhs, rhs in pairs { j = "j", k = "k", ["<Down>"] = "j", ["<Up>"] = "k" } do
  map({ "n", "x" }, lhs, ("v:count ? '%s' : 'g%s'"):format(rhs, rhs), { expr = true, desc = "move by screen line" })
end

-- keep the selection when indenting
map("x", "<", "<gv", { desc = "indent left" })
map("x", ">", ">gv", { desc = "indent right" })

-- paste over a selection without losing the yanked text
map("x", "p", "P", { desc = "paste without yanking selection" })

-- diagnostics
map("n", "<leader>lf", function()
  vim.diagnostic.open_float { border = "rounded" }
end, { desc = "diagnostic float" })
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "diagnostic loclist" })
local function jump(count)
  return function()
    vim.diagnostic.jump {
      count = count,
      on_jump = function(_, bufnr)
        vim.diagnostic.open_float { bufnr = bufnr, scope = "cursor", focus = false, border = "rounded" }
      end,
    }
  end
end
map("n", "[d", jump(-1), { desc = "diagnostic previous" })
map("n", "]d", jump(1), { desc = "diagnostic next" })

-- debug
map("n", "<leader>db", "<cmd>DapToggleBreakpoint<CR>", { desc = "debug toggle breakpoint" })
map("n", "<leader>dc", "<cmd>DapContinue<CR>", { desc = "debug start/continue" })
map("n", "<leader>dus", function()
  local widgets = require "dap.ui.widgets"
  widgets.sidebar(widgets.scopes).open()
end, { desc = "debug open sidebar" })
