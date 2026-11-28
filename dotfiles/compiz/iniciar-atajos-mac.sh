#!/usr/bin/env bash
# Toque de ⌘ -> menú Whisker, y teclas Mac ya aplicadas en
# org.gnome.desktop.wm.keybindings (que es lo que lee Compiz).
export DISPLAY="${DISPLAY:-:0}"
export XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

pgrep -x xcape >/dev/null 2>&1 || nohup xcape -e 'Control_L=Menu' >/tmp/opencode/xcape-mac.log 2>&1 &
pgrep -f '[m]enu-mac.py' >/dev/null 2>&1 || nohup python3 "$HOME/.local/bin/menu-mac.py" >/tmp/opencode/menu-mac.log 2>&1 &
