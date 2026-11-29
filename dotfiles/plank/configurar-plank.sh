#!/usr/bin/env bash
# Configura el dock Plank abajo y deja la barra superior de Xfce mínima.
# Se usa junto con la sesión Compiz de dotfiles/compiz/.
set -euo pipefail

export DISPLAY="${DISPLAY:-:0}"
export XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

HOME_DIR="${HOME:-/home/yorbimv}"
P="net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/"

# Dock abajo, centrado, con zoom como macOS.
gsettings set "$P" position 'bottom'
gsettings set "$P" alignment 'center'
gsettings set "$P" items-alignment 'center'
gsettings set "$P" icon-size 48
gsettings set "$P" zoom-enabled true
gsettings set "$P" zoom-percent 175
gsettings set "$P" hide-mode 'none'
gsettings set "$P" theme 'Default'
gsettings set "$P" show-dock-item false
gsettings set "$P" offset 0

# Lanzador del menú dentro del dock.
mkdir -p "$HOME_DIR/.local/share/applications" \
         "$HOME_DIR/.config/plank/dock1/launchers"

# Evita el duplicado de Celluloid que Plank vuelve a añadir solo.
rm -f "$HOME_DIR/.config/plank/dock1/launchers/io.github.celluloid_player.Celluloid-1.dockitem"

cat > "$HOME_DIR/.local/share/applications/yorbimv-whisker.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=Menú
GenericName=Menú de aplicaciones
Comment=Abrir el menú estilo macOS
Exec=xfce4-popup-whiskermenu
Icon=org.xfce.panel.whiskermenu
Terminal=false
NoDisplay=true
Categories=Utility;
EOF

cat > "$HOME_DIR/.config/plank/dock1/launchers/yorbimv-whisker.dockitem" <<EOF
[PlankDockItemPreferences]
Launcher=file://$HOME_DIR/.local/share/applications/yorbimv-whisker.desktop
EOF

gsettings set "$P" dock-items "['yorbimv-whisker.dockitem', 'brave-browser.dockitem', 'com.microsoft.VSCode.dockitem', 'nemo.dockitem', 'io.github.celluloid_player.Celluloid.dockitem', 'rustdesk.dockitem', 'guvcview.dockitem', 'thunderbird.dockitem', 'org.gnome.Calendar.dockitem', 'xviewer.dockitem']"

# Barra superior: solo Whisker (⌘), separador extensible, bandeja y reloj.
xfconf-query -c xfce4-panel -p /panels/panel-1/plugin-ids \
  -t int -s 1 -t int -s 3 -t int -s 6 -t int -s 12
xfconf-query -c xfce4-panel -p /panels/panel-1/size -t int -s 28
xfconf-query -c xfce4-panel -p /panels/panel-1/icon-size -t int -s 20

# Aplicar los cambios.
pkill -x plank 2>/dev/null || true
pkill -x xfce4-panel 2>/dev/null || true
sleep 2
nohup xfce4-panel >/tmp/opencode/xfce-panel-restart.log 2>&1 &
sleep 3
nohup plank >/tmp/opencode/plank-restart.log 2>&1 &

echo "Dock Plank abajo y panel superior mínimo configurados."
