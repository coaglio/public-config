#!/usr/bin/env bash
# Sets up this Neovim config on a Debian/Kali/Ubuntu machine. Safe to run again.
#   ./install.sh                         installs as ~/.config/nvim
#   NVIM_APPNAME=nvim-new ./install.sh   installs side by side with another config
set -euo pipefail

src=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)
export NVIM_APPNAME=${NVIM_APPNAME:-nvim}
config_home=${XDG_CONFIG_HOME:-$HOME/.config}
data_home=${XDG_DATA_HOME:-$HOME/.local/share}
dest=$config_home/$NVIM_APPNAME

step() { printf '\n==> %s\n' "$*"; }

step "System packages"
packages=(neovim git curl unzip tar gzip gcc make ripgrep fd-find xclip golang-go fontconfig)
missing=()
for p in "${packages[@]}"; do
  dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -q 'ok installed' || missing+=("$p")
done
if ((${#missing[@]})) && [[ -z ${SKIP_APT:-} ]]; then
  echo "installing: ${missing[*]}"
  sudo apt-get update
  sudo apt-get install -y "${missing[@]}"
elif ((${#missing[@]})); then
  echo "SKIP_APT set, not installing: ${missing[*]}"
fi

if ! nvim --clean --headless "+lua vim.cmd(vim.fn.has('nvim-0.12') == 1 and 'qa' or 'cq')" 2>/dev/null; then
  echo "This config needs Neovim 0.12 or newer; found: $(nvim --version | head -1)" >&2
  exit 1
fi

step "Nerd Font"
if fc-list | grep -qi 'nerd font'; then
  echo "already installed"
else
  tmp=$(mktemp -d)
  trap 'rm -rf "$tmp"' EXIT
  curl -fL -o "$tmp/font.tar.xz" \
    https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz
  mkdir -p "$data_home/fonts/JetBrainsMonoNerd"
  tar -xJf "$tmp/font.tar.xz" -C "$data_home/fonts/JetBrainsMonoNerd"
  fc-cache -f
  echo "installed: now select 'JetBrainsMono Nerd Font' in your terminal"
fi

step "Config in $dest"
if [[ $(readlink -f "$dest" || true) == "$src" ]]; then
  echo "already in place"
else
  if [[ -e $dest || -L $dest ]]; then
    backup=$dest.backup-$(date +%Y%m%d-%H%M%S)
    mv "$dest" "$backup"
    echo "previous config saved to $backup"
    # plugins of the old config would clash with the new ones
    if [[ -e $data_home/$NVIM_APPNAME ]]; then
      mv "$data_home/$NVIM_APPNAME" "$data_home/$(basename "$backup")"
      echo "previous plugins saved to $data_home/$(basename "$backup")"
    fi
  fi
  mkdir -p "$config_home"
  cp -a "$src" "$dest"
fi

step "Plugins (versions from lazy-lock.json)"
nvim --headless "+Lazy! restore" +qa
# a clean start proves the theme cache exists
nvim --headless "+lua require('base46').load_all_highlights()" +qa

step "LSP servers, tools and parsers"
nvim --headless "+luafile $dest/scripts/bootstrap.lua"

step "Done. Run: $([[ $NVIM_APPNAME == nvim ]] || echo "NVIM_APPNAME=$NVIM_APPNAME ")nvim"
