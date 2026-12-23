# Neovim config

NvChad v2.5, theme pastelbeans, with Go, Lua, Python and Bash support.
Needs Neovim 0.12+ and Debian/Kali/Ubuntu.

## New machine

Copy this folder there (or `git clone` it) and run `./install.sh`.
It installs the system packages (asks for sudo), a Nerd Font, the plugins at the
versions in `lazy-lock.json`, the LSP servers and the treesitter parsers.
An existing `~/.config/nvim` is moved to a backup, never deleted.

## Where things are

- `lua/configs/tools.lua`: LSP servers, tools and parsers to install
- `lua/configs/lspconfig.lua`: LSP settings
- `lua/plugins/init.lua`: plugins
- `lua/mappings.lua`: keymaps
- `lua/chadrc.lua`: theme and UI

To update the plugins run `:Lazy sync`, then save the new `lazy-lock.json`.
