-- Run headless by install.sh: installs Mason packages, then treesitter parsers
local tools = require "configs.tools"
local failed = {}

local function log(msg)
  io.stdout:write(msg .. "\n")
end

require("lazy").load { plugins = { "mason.nvim", "nvim-treesitter" } }

local wanted = vim.list_extend({}, tools.mason)
if vim.fn.executable "go" == 1 then
  vim.list_extend(wanted, tools.mason_go)
else
  log "Go not found: skipping the Go tools"
end

local registry = require "mason-registry"
local refreshed = false
registry.refresh(function()
  refreshed = true
end)
vim.wait(60000, function()
  return refreshed
end)

local pending = 0
for _, name in ipairs(wanted) do
  local ok, pkg = pcall(registry.get_package, name)
  if not ok then
    table.insert(failed, name)
  elseif not pkg:is_installed() then
    pending = pending + 1
    log("installing " .. name)
    pkg:install({}, function(success)
      pending = pending - 1
      if not success then
        table.insert(failed, name)
      end
    end)
  end
end
if not vim.wait(600000, function()
  return pending == 0
end, 200) then
  table.insert(failed, "Mason (timeout)")
end

log "installing treesitter parsers"
local ok, err = pcall(function()
  require("nvim-treesitter").install(tools.parsers):wait(600000)
end)
if not ok then
  log(tostring(err))
end
local installed = require("nvim-treesitter").get_installed "parsers"
for _, lang in ipairs(tools.parsers) do
  if not vim.tbl_contains(installed, lang) then
    table.insert(failed, "parser " .. lang)
  end
end

if #failed > 0 then
  log("FAILED: " .. table.concat(failed, ", "))
  vim.cmd "cquit 1"
end
log "all tools installed"
vim.cmd "qall!"
