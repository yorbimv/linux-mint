#!/usr/bin/env bash
# Atajos estilo macOS para la sesión con Compiz (equivalentes a los de Cinnamon).
# Se aplican con gsettings/xfconf: no necesitan sudo y sobreviven al reinicio.
#
#   ./atajos-mac.sh
#
# Ojo: la tecla ⌘ física del MacBook emite Control_L y la Ctrl física emite
# Super_L (gracias a xkb 'ctrl:swap_lwin_lctl'), por eso:
#   ⌘+flecha  = <Control>flecha
#   Ctrl+flecha = <Super>flecha
set -euo pipefail

BASE=/org/compiz/profiles/Default/plugins
CORE="org.compiz.core:$BASE/core/"
GRID="org.compiz.grid:$BASE/grid/"
WALL="org.compiz.wall:$BASE/wall/"
SW="org.compiz.switcher:$BASE/switcher/"
PUT="org.compiz.put:$BASE/put/"
MOVE="org.compiz.move:$BASE/move/"
RESIZE="org.compiz.resize:$BASE/resize/"

# Cerrar / minimizar / maximizar / escritorio / menú de ventana
gsettings set "$CORE" close-window-key '<Control>q'
gsettings set "$CORE" minimize-window-key '<Control>m'
gsettings set "$CORE" maximize-window-key '<Shift><Control>m'
gsettings set "$CORE" show-desktop-key '<Super>d'
gsettings set "$CORE" window-menu-key '<Alt>space'

# ⌘ + flechas -> media pantalla
gsettings set "$GRID" put-left-key '<Control>Left'
gsettings set "$GRID" put-right-key '<Control>Right'
gsettings set "$GRID" put-top-key '<Control>Up'
gsettings set "$GRID" put-bottom-key '<Control>Down'

# Ctrl + flechas -> cambiar de escritorio
gsettings set "$WALL" left-key '<Super>Left'
gsettings set "$WALL" right-key '<Super>Right'
gsettings set "$WALL" up-key '<Super>Up'
gsettings set "$WALL" down-key '<Super>Down'

# Ctrl + Shift + flechas -> mover la ventana a otro escritorio
gsettings set "$WALL" left-window-key '<Super><Shift>Left'
gsettings set "$WALL" right-window-key '<Super><Shift>Right'
gsettings set "$WALL" up-window-key '<Super><Shift>Up'
gsettings set "$WALL" down-window-key '<Super><Shift>Down'

# ⌘Tab / ⌘⇧Tab -> cambiar de ventana
gsettings set "$SW" next-key '<Control>Tab'
gsettings set "$SW" prev-key '<Shift><Control>Tab'

# Mover y redimensionar con teclado
gsettings set "$MOVE" initiate-key '<Alt>F7'
gsettings set "$RESIZE" initiate-key '<Alt>F8'

# ⌘ + Ctrl + flechas -> mover la ventana a otro monitor (plugin put)
ACTUAL=$(gsettings get "$CORE" active-plugins)
NUEVO=$(python3 - "$ACTUAL" <<'PY'
import ast, sys
plugins = ast.literal_eval(sys.argv[1])
if 'put' not in plugins:
    plugins.append('put')
print(repr(plugins))
PY
)
gsettings set "$CORE" active-plugins "$NUEVO"
gsettings set "$PUT" put-previous-output-key '<Control><Super>Left'
gsettings set "$PUT" put-next-output-key '<Control><Super>Right'

# Toque de ⌘ -> Menu (xcape) -> abrir el menú Whisker
xfconf-query --channel xfce4-keyboard-shortcuts \
  --property /commands/custom/Menu --create --type string \
  --set xfce4-popup-whiskermenu

echo "Atajos estilo Mac aplicados a Compiz."
echo "Para que cargue el plugin put reinicia Compiz:  compiz --replace --sm-disable &"
