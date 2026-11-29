#!/usr/bin/env bash
# Sesión estilo macOS: Compiz (efectos), panel superior mínimo y dock Plank abajo.
# Se lanza desde ~/.config/autostart/compiz-mac.desktop al iniciar sesión.
export DISPLAY="${DISPLAY:-:0}"
export XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
export XDG_CURRENT_DESKTOP=XFCE

sleep 6
pgrep -x compiz >/dev/null 2>&1 || nohup compiz --replace --sm-disable >/tmp/opencode/compiz-autostart.log 2>&1 &
sleep 5
pgrep -x xfce4-panel >/dev/null 2>&1 || nohup xfce4-panel >/tmp/opencode/xfce-panel-autostart.log 2>&1 &
pgrep -x nemo-desktop >/dev/null 2>&1 || nohup nemo-desktop >/tmp/opencode/nemo-desktop-autostart.log 2>&1 &
pgrep -x plank >/dev/null 2>&1 || nohup plank >/tmp/opencode/plank-autostart.log 2>&1 &
"$HOME/.local/bin/iniciar-atajos-mac"
