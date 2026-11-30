#!/usr/bin/env bash
# Instalar rclone y montar Google Drive en ~/.local SIN sudo.
# Uso: bash scripts/apps/google-drive.sh "$HOME/<correo>" gdrive
# El montaje real queda en ~/.nube/<correo>; en ~/ queda un enlace visible.
# Requiere: curl, unzip (ya presentes en Linux Mint).
# La autorización OAuth se hace una sola vez con: rclone authorize drive
set -euo pipefail
source "$(dirname "$0")/../lib.sh"

RCLONE_URL="https://downloads.rclone.org/rclone-current-linux-amd64.zip"
BIN_DIR="$HOME/.local/bin"
VISIBLE="${1:-$HOME/Google Drive}"
REMOTE="${2:-gdrive}"
NAME="$(basename "$VISIBLE")"
HIDDEN="$HOME/.nube/$NAME"
UNIT="$HOME/.config/systemd/user/rclone-${REMOTE}.service"

mkdir -p "$BIN_DIR" "$HOME/.nube"

if [ -x "$BIN_DIR/rclone" ]; then
    echo "rclone ya está instalado: $($BIN_DIR/rclone version | head -1)"
else
    echo "Descargando rclone..."
    TMP=$(mktemp -d)
    trap 'rm -rf "$TMP"' EXIT
    curl -fL --retry 3 -o "$TMP/rclone.zip" "$RCLONE_URL"
    unzip -oq "$TMP/rclone.zip" -d "$TMP/extract"
    BIN=$(find "$TMP/extract" -type f -name rclone -perm -u+x | head -1)
    [ -n "$BIN" ] || { echo "ERROR: no se encontró el binario rclone"; exit 1; }
    cp "$BIN" "$BIN_DIR/rclone"
    chmod +x "$BIN_DIR/rclone"
    echo "Instalado: $($BIN_DIR/rclone version | head -1)"
fi

echo "Añadiendo ~/.local/bin al PATH de sesiones nuevas (si falta)..."
if ! grep -q '\.local/bin' "$HOME/.profile" 2>/dev/null; then
    printf '\n# Clientes de nube instalados sin sudo\nif [ -d "$HOME/.local/bin" ] ; then\n    PATH="$HOME/.local/bin:$PATH"\nfi\n' >> "$HOME/.profile"
fi

# Montaje oculto + enlace visible (evita que GVFS lo liste en "Dispositivos").
preparar_montaje_nube "$VISIBLE" "$HIDDEN"
nemo_bookmark "$VISIBLE"

# Puerto local de estadísticas para el applet del panel (uno por remote).
case "$REMOTE" in
  gdrive)  RC_PORT=5572 ;;
  gdrive2) RC_PORT=5573 ;;
  gdrive3) RC_PORT=5574 ;;
  *)       RC_PORT=5581; warn "Puerto rc genérico $RC_PORT: ajústalo si colisiona" ;;
esac

echo "Creando $UNIT ..."
mkdir -p "$(dirname "$UNIT")"
cat > "$UNIT" <<EOF
[Unit]
Description=Montar Google Drive (rclone) en ~/.nube/${NAME}
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
ExecStart=%h/.local/bin/rclone mount ${REMOTE}: "%h/.nube/${NAME}" \\
  --vfs-cache-mode writes \\
  --vfs-cache-max-age 24h \\
  --dir-cache-time 72h \\
  --poll-interval 1m \\
  --umask 002 \\
  --timeout 1h \\
  --retries 3 \\
  --rc \\
  --rc-addr 127.0.0.1:${RC_PORT} \\
  --rc-no-auth
ExecStop=-/bin/fusermount -uz "%h/.nube/${NAME}"
Restart=on-failure
RestartSec=10

[Install]
WantedBy=default.target
EOF

systemctl --user daemon-reload
systemctl --user enable "$(basename "$UNIT")"

echo
echo "=== Autorización (solo la primera vez) ==="
echo "  $BIN_DIR/rclone authorize drive"
echo "  Inicia sesión y pega el token en ~/.config/rclone/rclone.conf:"
echo "  [$REMOTE]"
echo "  type = drive"
echo "  scope = drive"
echo "  token = {\"access_token\":...,\"refresh_token\":...,\"token_type\":\"Bearer\",\"expiry\":...}"
echo "  chmod 600 ~/.config/rclone/rclone.conf"
echo
echo "=== Arrancar ==="
echo "  systemctl --user start $(basename "$UNIT")"
echo
echo "Ejemplo para otra cuenta:"
echo "  bash scripts/apps/google-drive.sh \"\$HOME/otra@gmail.com\" gdrive2"
