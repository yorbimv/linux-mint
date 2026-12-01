#!/usr/bin/env bash
# Alternativa sin sudo: Google Chrome desde Flathub.
# AVISO: es un envoltorio comunitario NO verificado por Google; el instalador
# principal es scripts/apps/chrome.sh (el .deb oficial extraído en ~/.local).
# Uso: bash scripts/apps/chrome-flatpak.sh
set -euo pipefail
source "$(dirname "$0")/../lib.sh"

say "Google Chrome (Flatpak, alternativa no oficial)"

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

# Si ya está el Chrome oficial, NO se crea el wrapper: ~/.local/bin/google-chrome
# debe seguir apuntando al binario del .deb de Google.
if [[ -f "$HOME/.local/chrome-deb/opt/google/chrome/chrome" || -x /usr/bin/google-chrome-stable ]]; then
  note "Chrome oficial detectado: no se sobrescribe ~/.local/bin/google-chrome"
  note "Para abrir esta versión Flatpak usa: flatpak run com.google.Chrome"
else
  mkdir -p "$HOME/.local/bin"
  cat > "$HOME/.local/bin/google-chrome" <<'EOF'
#!/usr/bin/env bash
exec flatpak run com.google.Chrome "$@"
EOF
  chmod +x "$HOME/.local/bin/google-chrome"
  note "Lanzador: ~/.local/bin/google-chrome"
fi

note "Para quitar esta alternativa: flatpak --user uninstall com.google.Chrome"
ok "Flatpak listo (no es el paquete oficial de Google)."
