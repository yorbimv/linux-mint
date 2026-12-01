#!/usr/bin/env bash
# Instalar Google Chrome desde Flathub a nivel de usuario (sin sudo).
# Uso: bash scripts/apps/chrome.sh
# Motivo: en este equipo el diálogo de zenity para la contraseña de sudo no responde.
# El paquete de Flathub es un envoltorio comunitario que usa el binario oficial.
set -euo pipefail
source "$(dirname "$0")/../lib.sh"

say "Google Chrome (Flatpak de usuario)"
if ! have flatpak; then
  warn "Flatpak no está instalado. Instálalo una vez con: sudo apt install flatpak"
  exit 1
fi

flatpak --user remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

if flatpak --user info com.google.Chrome >/dev/null 2>&1; then
  VERSION="$(flatpak --user list --app --columns=application,version 2>/dev/null | awk '$1 == "com.google.Chrome" {print $2}')"
  note "Ya instalado: Google Chrome ${VERSION:- (versión desconocida)}"
else
  echo "Descargando Google Chrome y su entorno (puede tardar unos minutos)..."
  flatpak --user install -y flathub com.google.Chrome
fi

mkdir -p "$HOME/.local/bin"
cat > "$HOME/.local/bin/google-chrome" <<'EOF'
#!/usr/bin/env bash
# Lanzador equivalente al `google-chrome` del paquete apt.
exec flatpak run com.google.Chrome "$@"
EOF
chmod +x "$HOME/.local/bin/google-chrome"
note "Lanzador: ~/.local/bin/google-chrome"

if have xdg-settings; then
  note "El navegador predeterminado sigue siendo Brave; para cambiarlo:"
  note "  xdg-settings set default-web-browser com.google.Chrome.desktop"
fi
ok "Chrome listo. Se actualiza con: flatpak update"
