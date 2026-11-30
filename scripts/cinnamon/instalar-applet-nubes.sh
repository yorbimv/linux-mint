#!/usr/bin/env bash
# Instalar y activar en el panel el applet de estado de las nubes (rclone).
# Uso: bash scripts/cinnamon/instalar-applet-nubes.sh
set -euo pipefail
source "$(dirname "$0")/../lib.sh"

UUID="cloud-sync@yorbimv"
ORIGEN="$REPO/dotfiles/cinnamon/applets/$UUID"
DESTINO="$HOME/.local/share/cinnamon/applets/$UUID"

say "Applet de estado de nubes"
mkdir -p "$DESTINO"
cp -a "$ORIGEN/." "$DESTINO/"
chmod +x "$DESTINO/status.py"
note "Instalado en $DESTINO"

export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"
python3 - <<'PY'
import ast, subprocess

uuid = "cloud-sync@yorbimv"
clave = "org.cinnamon"
actuales = ast.literal_eval(subprocess.check_output(
    ["gsettings", "get", clave, "enabled-applets"], text=True).strip())

if any(f":{uuid}:" in s for s in actuales):
    print("Ya estaba activo en el panel")
else:
    panel = actuales[0].split(":")[0] if actuales else "panel1"
    pos = max([int(s.split(":")[2]) for s in actuales if ":right:" in s] or [-1]) + 1
    siguiente = int(subprocess.check_output(
        ["gsettings", "get", clave, "next-applet-id"], text=True).strip())
    actuales.append(f"{panel}:right:{pos}:{uuid}:{siguiente}")
    subprocess.check_call(["gsettings", "set", clave, "enabled-applets", str(actuales)])
    subprocess.check_call(["gsettings", "set", clave, "next-applet-id", str(siguiente + 1)])
    print(f"Activado: {panel}:right:{pos}:{uuid}:{siguiente}")
PY

warn "Reinicia Cinnamon para verlo: cinnamon --replace &"
ok "Applet listo."
