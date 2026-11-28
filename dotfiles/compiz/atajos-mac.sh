#!/usr/bin/env bash
# Atajos estilo macOS para la sesión con Compiz.
#
# Punto clave: Compiz lee los atajos de org.gnome.desktop.wm.keybindings
# (su capa de integración GNOME), NO de org.compiz.*. Escribir en
# org.compiz.core/wall/grid no tiene efecto en Ubuntu/Mint 24.04.
#
# La tecla ⌘ física del MacBook emite Control_L y la Ctrl física emite
# Super_L (xkb 'ctrl:swap_lwin_lctl'), por eso:
#   ⌘+flecha  = <Control>flecha
#   Ctrl+flecha = <Super>flecha
set -euo pipefail

G="org.gnome.desktop.wm.keybindings"

# Cerrar / minimizar / maximizar
gsettings set "$G" close    "['<Control>q']"
gsettings set "$G" minimize "['<Control>m']"
gsettings set "$G" maximize "['<Shift><Control>m']"

# ⌘ + flechas -> acoplar ventana a media pantalla (plugin grid)
gsettings set "$G" move-to-side-w "['<Control>Left']"
gsettings set "$G" move-to-side-e "['<Control>Right']"
gsettings set "$G" move-to-side-n "['<Control>Up']"
gsettings set "$G" move-to-side-s "['<Control>Down']"

# Ctrl + flechas -> cambiar de escritorio; Ctrl+Shift+flechas -> mover ventana
gsettings set "$G" switch-to-workspace-left  "['<Super>Left']"
gsettings set "$G" switch-to-workspace-right "['<Super>Right']"
gsettings set "$G" switch-to-workspace-up    "['<Super>Up']"
gsettings set "$G" switch-to-workspace-down  "['<Super>Down']"
gsettings set "$G" move-to-workspace-left    "['<Super><Shift>Left']"
gsettings set "$G" move-to-workspace-right   "['<Super><Shift>Right']"
gsettings set "$G" move-to-workspace-up      "['<Super><Shift>Up']"
gsettings set "$G" move-to-workspace-down    "['<Super><Shift>Down']"

# ⌘Tab / ⌘⇧Tab -> cambiar de ventana
gsettings set "$G" switch-applications        "['<Control>Tab']"
gsettings set "$G" switch-applications-backward "['<Shift><Control>Tab']"

# Mover / redimensionar con teclado
gsettings set "$G" begin-move   "['<Alt>F7']"
gsettings set "$G" begin-resize "['<Alt>F8']"

# Cuatro escritorios (viewports) en Compiz
CORE="org.compiz.core:/org/compiz/profiles/Default/plugins/core/"
gsettings set "$CORE" hsize 4
gsettings set "$CORE" vsize 1
ACTUAL=$(gsettings get "$CORE" active-plugins)
NUEVO=$(python3 - "$ACTUAL" <<'PY'
import ast, sys
plugins = ast.literal_eval(sys.argv[1])
for p in ('cube', 'wobbly', 'expo', 'scale', 'switcher', 'grid', 'put'):
    if p not in plugins:
        plugins.append(p)
print(repr(plugins))
PY
)
gsettings set "$CORE" active-plugins "$NUEVO"

# Toque de ⌘ -> menú Whisker: xcape convierte el toque en Menu y
# ~/.local/bin/menu-mac.py lo abre. Ver dotfiles/compiz/README.md.
echo "Atajos estilo Mac aplicados a Compiz."
echo "Reinicia Compiz para recargar los plugins: compiz --replace --sm-disable &"
