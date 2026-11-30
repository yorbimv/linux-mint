#!/usr/bin/env bash
# Configurar Nemo para que las nubes se vean como carpetas, no como dispositivos.
# Uso: bash scripts/apps/nemo-nube.sh
# Se ejecuta desde el paso 09-apps y después de montar cada nube.
set -euo pipefail
source "$(dirname "$0")/../lib.sh"

export DISPLAY="${DISPLAY:-:0}" XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"

say "Nemo: nubes como carpetas"

gsettings set org.nemo.desktop volumes-visible false 2>/dev/null || true
gsettings set org.nemo.desktop show-orphaned-desktop-icons false 2>/dev/null || true
note "volumes-visible=false · show-orphaned-desktop-icons=false"

# Un marcador por cada enlace visible creado en ~/.nube.
python3 - <<'PY'
import os, urllib.parse
home = os.path.expanduser("~")
hidden = os.path.join(home, ".nube")
bm = os.path.join(home, ".config", "gtk-3.0", "bookmarks")
os.makedirs(os.path.dirname(bm), exist_ok=True)
lines = open(bm, encoding="utf-8").read().splitlines() if os.path.exists(bm) else []
cambios = 0
if os.path.isdir(hidden):
    for name in sorted(os.listdir(hidden)):
        visible = os.path.join(home, name)
        target = os.path.join(hidden, name)
        if not (os.path.islink(visible) and os.path.realpath(visible) == target):
            continue
        uri = "file://" + urllib.parse.quote(visible, safe="/")
        if uri not in lines:
            lines.append(uri)
            cambios += 1
if lines:
    with open(bm, "w", encoding="utf-8") as f:
        f.write("\n".join(lines) + "\n")
print(f"Marcadores de nube añadidos: {cambios}")
PY

if command -v nemo-desktop >/dev/null 2>&1; then
  pkill -f '^/usr/bin/nemo-desktop$' 2>/dev/null || true
  nohup /usr/bin/nemo-desktop >/tmp/opencode/nemo-desktop.log 2>&1 &
fi
note "Si una ventana de Nemo ya estaba abierta, ciérrala y vuelve a abrirla."
ok "Nemo configurado."
