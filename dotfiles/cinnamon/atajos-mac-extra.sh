#!/usr/bin/env bash
# Atajos de macOS que faltaban en Cinnamon, además de atajos-mac.sh.
#
# La tecla física ⌘ emite Control_L (ctrl:swap_lwin_lctl), por eso los atajos
# de edición (⌘C, ⌘V, ⌘Z, ⌘A, ⌘S, ⌘F…) ya funcionan dentro de las apps.
# Aquí se añaden los atajos de escritorio/sistema que no son internos de una app.
#
#   ./atajos-mac-extra.sh            aplica los atajos
#   ./atajos-mac-extra.sh --revertir vuelve a los valores anteriores
set -uo pipefail

export DISPLAY="${DISPLAY:-:0}"
export XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

BIN="$HOME/.local/bin"
CAP="$HOME/Imágenes/Capturas"
WM=org.cinnamon.desktop.keybindings.wm
CUSTOM="org.cinnamon.desktop.keybindings.custom-keybinding:/org/cinnamon/desktop/keybindings/custom-keybindings"
MODO="${1:-aplicar}"

mkdir -p "$BIN" "$CAP"

TERM_KEYS='org.gnome.Terminal.Legacy.Keybindings:/org/gnome/terminal/legacy/keybindings/'

if [[ "$MODO" == "--revertir" ]]; then
    gsettings set org.cinnamon.desktop.keybindings custom-list "@as []"
    for id in mac-ajustes mac-captura mac-captura-area mac-forzar-salida mac-overview; do
        gsettings reset-recursively "$CUSTOM/$id/" 2>/dev/null || true
    done
    gsettings set "$TERM_KEYS" new-tab '<Control><Shift>t'
    gsettings set "$WM" switch-group "['<Alt>Above_Tab']"
    gsettings set "$WM" switch-group-backward "['<Shift><Alt>Above_Tab']"
    gsettings set "$WM" switch-to-workspace-down "['<Super>Down', '<Control><Alt>Down']"
    rm -f "$BIN/mac-captura" "$BIN/mac-captura-area" "$BIN/mac-overview"
    bash "$(dirname "$0")/nemo-cmd-delete.sh" --revertir
    echo "Atajos Mac extra restaurados a los valores de Cinnamon."
    exit 0
fi

# ⌘Espacio se añade al atajo nativo del WM "switch-to-workspace-down" (ver abajo),
# que en Cinnamon alterna la vista de aplicaciones. Un atajo personalizado
# funciona para abrirla, pero el buscador captura Espacio y no permite cerrarla.
rm -f "$BIN/mac-overview"

# ⌘⇧3 / ⌘⇧4: captura completa / captura de área.
cat > "$BIN/mac-captura" <<'EOF'
#!/bin/sh
mkdir -p "$HOME/Imágenes/Capturas"
exec gnome-screenshot -f "$HOME/Imágenes/Capturas/Captura-$(date +%Y%m%d-%H%M%S).png"
EOF

cat > "$BIN/mac-captura-area" <<'EOF'
#!/bin/sh
mkdir -p "$HOME/Imágenes/Capturas"
exec gnome-screenshot -a -f "$HOME/Imágenes/Capturas/Captura-$(date +%Y%m%d-%H%M%S).png"
EOF

chmod +x "$BIN/mac-captura" "$BIN/mac-captura-area"

crear() {
    local id="$1" nombre="$2" cmd="$3" binding="$4"
    gsettings set "$CUSTOM/$id/" name "$nombre"
    gsettings set "$CUSTOM/$id/" command "$cmd"
    gsettings set "$CUSTOM/$id/" binding "$binding"
}

crear mac-ajustes       'Ajustes (⌘,)'        'cinnamon-settings'      "['<Control>comma']"
crear mac-captura       'Captura (⌘⇧3)'       "$BIN/mac-captura"       "['<Shift><Control>3']"
crear mac-captura-area  'Captura área (⌘⇧4)'  "$BIN/mac-captura-area"  "['<Shift><Control>4']"
crear mac-forzar-salida 'Monitor (⌘⌥Esc)'     'gnome-system-monitor'   "['<Control><Mod5>Escape']"

gsettings set org.cinnamon.desktop.keybindings custom-list \
  "['mac-ajustes', 'mac-captura', 'mac-captura-area', 'mac-forzar-salida']"

# ⌘Espacio: atajo nativo del WM para la vista de aplicaciones.
# "switch-to-workspace-down" llama a Main.overview.toggle() en Cinnamon.
gsettings reset-recursively "$CUSTOM/mac-overview/" 2>/dev/null || true
gsettings set "$WM" switch-to-workspace-down "['<Super>Down', '<Control><Alt>Down', '<Control>space']"

# ⌘` / ⌘⇧`: cambiar entre ventanas de la misma aplicación.
gsettings set "$WM" switch-group "['<Alt>Above_Tab', '<Control>grave']"
gsettings set "$WM" switch-group-backward "['<Shift><Alt>Above_Tab', '<Shift><Control>grave']"

# ⌘T: nueva pestaña en GNOME Terminal.
# La tecla física ⌘ emite Control_L, así que el atajo real es Ctrl+T.
gsettings set "$TERM_KEYS" new-tab '<Control>t'

echo "Atajos Mac extra aplicados:"
echo "  ⌘,        Ajustes de Cinnamon"
echo "  ⌘Espacio  Vista de aplicaciones (nativa)"
echo '  ⌘`        Ventanas de la misma app'
echo "  ⌘⇧3/4     Captura completa / de área"
echo "  ⌘⌥Esc     Monitor del sistema (forzar salida)"
echo "  ⌘T        Nueva pestaña de terminal"
