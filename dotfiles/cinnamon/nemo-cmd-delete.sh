#!/usr/bin/env bash
# Activa ⌘⌫ (Cmd+Suprimir) para mover archivos a la papelera en Nemo.
# Nemo solo acepta Supr/Shift+Supr; su archivo accels no cubre esa acción.
# El daemon captura Ctrl+BackSpace solo con Nemo enfocado y envía Supr.
#
#   ./nemo-cmd-delete.sh            instala y arranca
#   ./nemo-cmd-delete.sh --revertir desinstala
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BIN="$HOME/.local/bin/nemo-cmd-delete.py"
AUTOSTART="$HOME/.config/autostart/nemo-cmd-delete.desktop"
MODO="${1:-aplicar}"

# Termina solo el daemon (python3 .../nemo-cmd-delete.py). Evita pkill -f,
# que también puede coincidir con la shell que ejecuta este script.
parar_daemon() {
  local pid cmd
  for pid in $(pgrep -x python3 2>/dev/null || true); do
    cmd="$(tr '\0' ' ' < "/proc/$pid/cmdline" 2>/dev/null || true)"
    case "$cmd" in
      *nemo-cmd-delete.py*) kill "$pid" 2>/dev/null || true ;;
    esac
  done
}

case "$MODO" in
  --revertir)
    parar_daemon
    rm -f "$AUTOSTART" "$BIN" "$HOME/.cache/nemo-cmd-delete.lock"
    echo "⌘⌫ en Nemo desactivado."
    ;;
  aplicar)
    if ! python3 -c 'import Xlib, Xlib.ext.xtest' 2>/dev/null; then
      echo "ERROR: falta python3-xlib. Instálalo con: sudo apt install python3-xlib"
      exit 1
    fi
    mkdir -p "$(dirname "$BIN")" "$(dirname "$AUTOSTART")"
    install -m 0755 "$DIR/nemo-cmd-delete.py" "$BIN"
    cat > "$AUTOSTART" <<EOF
[Desktop Entry]
Type=Application
Name=Nemo: Cmd+Suprimir mueve a la papelera
Comment=Convierte Ctrl+BackSpace en Supr solo cuando Nemo tiene el foco
Exec=python3 "$BIN"
Terminal=false
NoDisplay=true
X-GNOME-Autostart-enabled=true
EOF
    parar_daemon
    setsid -f python3 "$BIN" >/dev/null 2>&1
    echo "⌘⌫ en Nemo activado (solo con Nemo enfocado)."
    ;;
  *)
    echo "Uso: $0 [--revertir]"
    exit 1
    ;;
esac
