#!/usr/bin/env bash
# Animaciones de ventanas en Cinnamon (Muffin) y en las aplicaciones GTK.
#
#   ./animaciones.sh             activa todas las animaciones
#   ./animaciones.sh --revertir  vuelve a los valores por defecto
#
# No necesita sudo: escribe en el dconf del usuario.
set -uo pipefail

export DISPLAY="${DISPLAY:-:0}"
export XAUTHORITY="${XAUTHORITY:-$HOME/.Xauthority}"
export DBUS_SESSION_BUS_ADDRESS="${DBUS_SESSION_BUS_ADDRESS:-unix:path=/run/user/$(id -u)/bus}"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"

MODO="${1:-aplicar}"

CLAVES_CINNAMON=(
    desktop-effects
    desktop-effects-change-size
    desktop-effects-close
    desktop-effects-map
    desktop-effects-minimize
    desktop-effects-on-dialogs
    desktop-effects-on-menus
    desktop-effects-workspace
    startup-animation
    window-effect-speed
)

if [[ "$MODO" == "--revertir" ]]; then
    for clave in "${CLAVES_CINNAMON[@]}"; do
        gsettings reset org.cinnamon "$clave"
    done
    gsettings reset org.cinnamon.desktop.interface enable-animations
    gsettings reset org.gnome.desktop.interface enable-animations
    gsettings reset org.cinnamon.desktop.interface toolkit-accessibility
    gsettings reset org.gnome.desktop.interface toolkit-accessibility
    echo "Animaciones: valores por defecto de Cinnamon restaurados."
    exit 0
fi

# Muffin: abrir, cerrar, minimizar, acoplar, menús, diálogos y escritorios.
gsettings set org.cinnamon desktop-effects true
gsettings set org.cinnamon desktop-effects-change-size true
gsettings set org.cinnamon desktop-effects-close 'traditional'
gsettings set org.cinnamon desktop-effects-map 'traditional'
gsettings set org.cinnamon desktop-effects-minimize 'traditional'
gsettings set org.cinnamon desktop-effects-on-dialogs true
gsettings set org.cinnamon desktop-effects-on-menus true
gsettings set org.cinnamon desktop-effects-workspace true
gsettings set org.cinnamon startup-animation true
gsettings set org.cinnamon window-effect-speed 1

# GTK: animaciones de Cinnamon y de las aplicaciones (Brave, Nemo, Xed...).
gsettings set org.cinnamon.desktop.interface enable-animations true
gsettings set org.gnome.desktop.interface enable-animations true
gsettings set org.cinnamon.desktop.interface toolkit-accessibility false
gsettings set org.gnome.desktop.interface toolkit-accessibility false

echo "Animaciones activadas: ventanas, menús, diálogos, escritorios y GTK."
echo "Comprobar: gsettings get org.cinnamon desktop-effects"
