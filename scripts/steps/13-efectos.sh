#!/usr/bin/env bash
# Efectos compatibles con Cinnamon/Muffin (sin Compiz, CCSM, Plank ni Xfce)
source "$(dirname "$0")/../lib.sh"
say "Efectos de Cinnamon: cubo, wobble, lámpara mágica, Burn My Windows y clics"
export DISPLAY="${DISPLAY:-:0}" XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

bash "$REPO/scripts/cinnamon/instalar-extensiones.sh"

echo
note "Activando extensiones (conserva cualquier otra que ya estuviera activa)..."
python3 - <<'PY'
import ast, subprocess
deseadas = [
    "Desktop-Cube-Reloaded@klangman",
    "mouse-click-effects@anaximeno",
    "compiz-windows-effect@hermes83.github.com",
    "CinnamonMagicLamp@klangman",
    "CinnamonBurnMyWindows@klangman",
]
try:
    actuales = ast.literal_eval(subprocess.check_output(
        ["gsettings", "get", "org.cinnamon", "enabled-extensions"],
        text=True).strip())
except Exception:
    actuales = []
merged = list(dict.fromkeys(list(actuales) + deseadas))
subprocess.check_call([
    "gsettings", "set", "org.cinnamon", "enabled-extensions",
    str(merged),  # GVariant usa comillas simples, no JSON
])
print("Activas:", ", ".join(merged))
PY

gsettings set org.cinnamon.muffin workspace-cycle true
note "Ciclo de escritorios en ambos sentidos: workspace-cycle=true"

echo
note "Aplicando la configuración de Burn My Windows..."
dest="$HOME/.config/cinnamon/spices/CinnamonBurnMyWindows@klangman/CinnamonBurnMyWindows@klangman.json"
mkdir -p "$(dirname "$dest")"
if [ -f "$dest" ]; then
  cp -a "$dest" "$dest.bak-$STAMP"
  note "Copia previa: $dest.bak-$STAMP"
fi
cp "$REPO/dotfiles/cinnamon/burn-my-windows.json" "$dest"
note "Cerrar rota entre Apparition, Morph y Wisps; minimizar/restaurar usa Magic Lamp."

warn "Para recargar Burn My Windows usa el menú ⚙️ → Recargar CinnamonBurnMyWindows@klangman."
warn "No lo recargues por D-Bus: en este equipo provocó un bloqueo de Cinnamon."
ok "Efectos aplicados. Si no se ven, reinicia Cinnamon con cinnamon --replace &"
