#!/usr/bin/env bash
# Instala Google Chrome OFICIAL desde el .deb de Google, sin sudo.
# El paquete se extrae en ~/.local/chrome-deb (mismo enfoque que guvcview):
# en este equipo el diálogo de contraseña de sudo no responde.
# Uso:
#   bash scripts/apps/chrome.sh [ruta/al/google-chrome-stable_current_amd64.deb]
set -euo pipefail
source "$(dirname "$0")/../lib.sh"

DEST="$HOME/.local/chrome-deb"
BIN="$HOME/.local/bin/google-chrome"
DESKTOP="$HOME/.local/share/applications/google-chrome.desktop"
ICON_DIR="$HOME/.local/share/icons/hicolor"
DEB_URL=https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb

say "Google Chrome oficial (deb de Google, sin sudo)"

DEB="${1:-}"
if [[ -z "$DEB" ]]; then
  for candidato in "$HOME/Descargas/google-chrome-stable_current_amd64.deb" \
                   "$HOME/Downloads/google-chrome-stable_current_amd64.deb"; do
    if [[ -f "$candidato" ]]; then DEB="$candidato"; break; fi
  done
fi
if [[ ! -f "$DEB" ]]; then
  warn "No encontré el .deb de Google. Descárgalo primero:"
  note "  wget -P ~/Descargas $DEB_URL"
  note "  bash scripts/apps/chrome.sh ~/Descargas/google-chrome-stable_current_amd64.deb"
  exit 1
fi

PAQUETE="$(dpkg-deb -f "$DEB" Package 2>/dev/null || true)"
VERSION="$(dpkg-deb -f "$DEB" Version 2>/dev/null || true)"
if [[ "$PAQUETE" != google-chrome-stable ]]; then
  warn "El archivo no es google-chrome-stable (paquete: ${PAQUETE:-desconocido})"
  exit 1
fi
note "Paquete oficial: $PAQUETE $VERSION"

if pgrep -f "$DEST/opt/google/chrome/chrome" >/dev/null 2>&1; then
  warn "Chrome está abierto; ciérralo antes de actualizarlo"
  exit 1
fi

echo "Extrayendo en $DEST ..."
rm -rf "$DEST"
mkdir -p "$DEST"
dpkg-deb -x "$DEB" "$DEST"

mkdir -p "$HOME/.local/bin" "$(dirname "$DESKTOP")"
cat > "$BIN" <<'EOF'
#!/usr/bin/env bash
# Google Chrome oficial: binario del .deb de Google extraído en ~/.local/chrome-deb.
exec "$HOME/.local/chrome-deb/opt/google/chrome/google-chrome" "$@"
EOF
chmod +x "$BIN"
ln -sf google-chrome "$HOME/.local/bin/google-chrome-stable"

for s in 16 24 32 48 64 128 256; do
  install -Dm644 "$DEST/opt/google/chrome/product_logo_${s}.png" \
    "$ICON_DIR/${s}x${s}/apps/google-chrome.png"
done

sed -e "s|/usr/bin/google-chrome-stable|$BIN|g" \
    -e "s|^Icon=google-chrome$|Icon=$ICON_DIR/256x256/apps/google-chrome.png|" \
    "$DEST/usr/share/applications/google-chrome.desktop" > "$DESKTOP"

VERSION_INSTALLED="$("$BIN" --version 2>/dev/null | tail -1)"
ok "Chrome listo: ${VERSION_INSTALLED:-versión no detectada}"
note "Lanzador: $DESKTOP"
note "Se actualiza descargando un .deb nuevo y repitiendo este script."
if have xdg-settings; then
  note "El navegador predeterminado sigue siendo Brave; para cambiarlo:"
  note "  xdg-settings set default-web-browser google-chrome.desktop"
fi
