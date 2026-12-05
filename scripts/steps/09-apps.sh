#!/usr/bin/env bash
# Aplicaciones: Brave, Firefox, VS Code y utilidades
source "$(dirname "$0")/../lib.sh"
say "Aplicaciones"
F="$REPO/paquetes/apt-extra.txt"

echo "• Brave Browser (repositorio oficial, se actualiza con apt)"
ask "  ¿Instalar Brave?" && sudo bash "$REPO/scripts/apps/brave.sh"

echo
echo "• Visual Studio Code estable (repositorio oficial de Microsoft)"
ask "  ¿Instalar VS Code?" && sudo bash "$REPO/scripts/apps/vscode.sh"

echo
echo "• Claude Code (CLI de IA, instalador oficial sin sudo)"
ask "  ¿Instalar Claude Code?" && bash "$REPO/scripts/apps/claude-code.sh"

echo
echo "• Google Chrome oficial (deb de Google en ~/.local, sin sudo)"
echo "  Descarga previa: https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb"
ask "  ¿Instalar/actualizar Google Chrome?" && bash "$REPO/scripts/apps/chrome.sh"

echo
echo "• Google Chrome Flatpak (alternativa sin sudo, paquete no verificado)"
ask "  ¿Instalar la alternativa Flatpak?" && bash "$REPO/scripts/apps/chrome-flatpak.sh"

echo
echo "• Firefox + locales en español"
ask "  ¿Instalar/actualizar Firefox y sus locales?" && apt_install firefox firefox-locale-es firefox-locale-en

echo
echo "• Visor de cámara guvcview (en ~/.local, sin sudo)"
ask "  ¿Instalar guvcview y v4l-utils?" && bash "$REPO/scripts/apps/guvcview.sh"

echo
echo "• Nubes (Google Drive/OneDrive) como carpetas en Nemo, no como dispositivos"
echo "  La autorización OAuth es manual: scripts/apps/google-drive.sh y onedrive.sh"
bash "$REPO/scripts/apps/nemo-nube.sh"
echo
echo "• Indicador de sincronización en el panel de Cinnamon"
bash "$REPO/scripts/cinnamon/instalar-applet-nubes.sh"

echo
[ -f "$F" ] && note "Otras apps en paquetes/apt-extra.txt:"
[ -f "$F" ] && grep -vE '^\s*(#|$)' "$F" | sed 's/^/    /'
[ -f "$F" ] && ask "  ¿Instalar esas utilidades?" && apt_install $(grep -vE '^\s*(#|$)' "$F" | tr '\n' ' ')

echo
if have flatpak; then
  note "Flatpak disponible. Inventario en paquetes/flatpak.txt (Chrome usa el deb oficial)"
fi
ok "Aplicaciones listas."
