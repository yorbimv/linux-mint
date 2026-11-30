#!/usr/bin/env bash
# Instalar y montar OneDrive con rclone en ~/.local SIN sudo.
# Uso: bash scripts/apps/onedrive.sh
# El montaje real queda en ~/.nube/OneDrive; en ~/OneDrive queda un enlace visible.
# Requiere: rclone (ver scripts/apps/google-drive.sh) ya instalado en ~/.local/bin.
set -euo pipefail
source "$(dirname "$0")/../lib.sh"

RCLONE="$HOME/.local/bin/rclone"
VISIBLE="$HOME/OneDrive"
HIDDEN="$HOME/.nube/OneDrive"
UNIT="$HOME/.config/systemd/user/rclone-onedrive.service"

if [ ! -x "$RCLONE" ]; then
    echo "ERROR: falta rclone. Ejecuta primero: bash scripts/apps/google-drive.sh"
    exit 1
fi

echo "=== Autorización (solo la primera vez) ==="
echo "  $RCLONE authorize onedrive"
echo "  Inicia sesión en el navegador y pega el token en ~/.config/rclone/rclone.conf:"
echo "  [onedrive]"
echo "  type = onedrive"
echo "  token = {\"access_token\":...,\"refresh_token\":...,\"token_type\":\"Bearer\",\"expiry\":...}"
echo "  drive_type = personal"
echo "  drive_id = <ID de https://graph.microsoft.com/v1.0/me/drive>"
echo "  chmod 600 ~/.config/rclone/rclone.conf"
echo

# Montaje oculto + enlace visible (evita que GVFS lo liste en "Dispositivos").
preparar_montaje_nube "$VISIBLE" "$HIDDEN"
nemo_bookmark "$VISIBLE"

echo "=== Servicio de usuario ==="
# 5580 queda reservado para OneDrive (Google Drive usa 5572-5574).
RC_PORT=5580
mkdir -p "$(dirname "$UNIT")"
cat > "$UNIT" <<EOF
[Unit]
Description=Montar OneDrive (rclone) en ~/.nube/OneDrive
After=network-online.target
Wants=network-online.target

[Service]
Type=simple
ExecStart=%h/.local/bin/rclone mount onedrive: "%h/.nube/OneDrive" \
  --vfs-cache-mode writes \
  --vfs-cache-max-age 24h \
  --dir-cache-time 72h \
  --poll-interval 1m \
  --umask 002 \
  --timeout 1h \
  --retries 3 \
  --rc \
  --rc-addr 127.0.0.1:${RC_PORT} \
  --rc-no-auth
ExecStop=-/bin/fusermount -uz "%h/.nube/OneDrive"
Restart=on-failure
RestartSec=10

[Install]
WantedBy=default.target
EOF
systemctl --user daemon-reload
systemctl --user enable rclone-onedrive.service
echo "Servicio instalado. Arranca con:"
echo "  systemctl --user start rclone-onedrive.service"
