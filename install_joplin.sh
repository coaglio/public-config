#!/usr/bin/env bash
#
# [+] Joplin AppImage Installer – versão corrigida
# [*] Detecta o mais novo Joplin-*.AppImage, copia, cria symlink e atalho
#

set -Eeuo pipefail

SOURCE_DIR="$HOME/Downloads"                         # onde você baixa
INSTALL_DIR="$HOME/.local/appimages/Joplin"          # pasta fixa da instalação
DESKTOP_DIR="$HOME/.local/share/applications"        # pasta do atalho
ICON_FILE="$INSTALL_DIR/joplin.png"
DESKTOP_FILE="$DESKTOP_DIR/joplin.desktop"
BIN_LINK="$INSTALL_DIR/Joplin.AppImage"              # link estável

echo "[*] Procurando AppImage em: $SOURCE_DIR"
LATEST=$(find "$SOURCE_DIR" -maxdepth 1 -type f -name 'Joplin-*.AppImage' -printf '%f\n' | sort -V | tail -n 1)

if [[ -z "${LATEST:-}" ]]; then
    echo "[!] Nenhum arquivo Joplin-*.AppImage encontrado em $SOURCE_DIR"
    exit 1
fi

SRC="$SOURCE_DIR/$LATEST"
DST="$INSTALL_DIR/$LATEST"

echo "[+] Detectado: $SRC"
mkdir -p "$INSTALL_DIR" "$DESKTOP_DIR"   # <-- garante as duas pastas

echo "[+] Copiando para $DST (mantendo original no Downloads)"
cp -f "$SRC" "$DST"

echo "[+] Tornando executável"
chmod +x "$DST"

echo "[+] Atualizando link estável $BIN_LINK -> $DST"
ln -sfn "$DST" "$BIN_LINK"

# baixa ícone apenas se não existir
if [[ ! -f "$ICON_FILE" ]]; then
  echo "[+] Baixando ícone"
  curl -fsSL "https://raw.githubusercontent.com/laurent22/joplin/dev/Assets/LinuxIcons/256x256.png" -o "$ICON_FILE"
fi

echo "[+] Criando/atualizando atalho de menu"
cat > "$DESKTOP_FILE" <<EOF
[Desktop Entry]
Name=Joplin
Exec=$BIN_LINK
Icon=$ICON_FILE
Type=Application
Categories=Office;Productivity;
Terminal=false
StartupNotify=true
EOF

echo "[*] Atualizando cache de aplicativos"
update-desktop-database "$DESKTOP_DIR" >/dev/null 2>&1 || true

echo "[✔] Instalação concluída!"
echo "    Abra pelo menu ou execute: $BIN_LINK"
