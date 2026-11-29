# Sesión estilo Mac con Compiz

Esta carpeta contiene los archivos que hacen que la sesión Compiz + panel Xfce
se comporte como macOS en el MacBook Pro A1278.

## Archivos

| Archivo | Para qué sirve |
| ------- | -------------- |
| `atajos-mac.sh` | Aplica los atajos estilo Mac en `org.gnome.desktop.wm.keybindings`. |
| `menu-mac.py` | Abre Whisker Menu cuando recibe la tecla `Menu`. |
| `iniciar-atajos-mac.sh` | Lanza `xcape` y `menu-mac.py` al iniciar sesión. |
| `iniciar-compiz-mac.sh` | Arranca Compiz, panel, `nemo-desktop`, Plank y los atajos. |

## Punto clave: dónde se guardan los atajos

Compiz, en Ubuntu/Linux Mint 24.04, **lee los atajos de
`org.gnome.desktop.wm.keybindings`** por su capa de integración GNOME. Escribir
en `org.compiz.core`, `org.compiz.wall` o `org.compiz.grid` no tiene efecto
aunque el valor aparezca en `gsettings get`. Por eso `atajos-mac.sh` solo
toca la rama de GNOME (más `hsize`/`active-plugins` en `org.compiz` para los
cuatro viewports y los efectos).

## Mapa de teclado del MacBook

El teclado se configura con `es(mac)` y `ctrl:swap_lwin_lctl`, por lo que:

- la tecla **⌘** física envía `Control_L`;
- la tecla **Ctrl** física envía `Super_L`.

En la tabla de abajo, «⌘+flecha» corresponde a `<Control>flecha` en gsettings,
y «Ctrl+flecha» a `<Super>flecha`.

| Tecla física | Acción |
| ------------ | ------ |
| toque suelto de `⌘` | abre Whisker Menu (`xcape` → `Menu` → `menu-mac.py`) |
| `⌘Q`, `⌘M`, `⌘⇧M` | cerrar, minimizar, maximizar |
| `⌘+flechas` | acoplar ventana a media pantalla (`grid`) |
| `⌘Tab` / `⌘⇧Tab` | cambiar de ventana |
| `Ctrl+flechas` | cambiar de escritorio/viewport (`wall`) |
| `Ctrl+⇧+flechas` | mover la ventana a otro escritorio |
| `Alt+F7` / `Alt+F8` | mover / redimensionar con teclado |

## Instalación

```bash
sudo apt install xcape compiz compiz-plugins \
  compizconfig-settings-manager xfce4-panel xfce4-whiskermenu-plugin python3-xlib

cp dotfiles/compiz/atajos-mac.sh ~/.local/bin/atajos-mac.sh
cp dotfiles/compiz/menu-mac.py ~/.local/bin/menu-mac.py
cp dotfiles/compiz/iniciar-atajos-mac.sh ~/.local/bin/iniciar-atajos-mac
cp dotfiles/compiz/iniciar-compiz-mac.sh ~/.local/bin/iniciar-compiz-mac
chmod +x ~/.local/bin/atajos-mac.sh ~/.local/bin/menu-mac.py \
  ~/.local/bin/iniciar-atajos-mac ~/.local/bin/iniciar-compiz-mac

dotfiles/plank/configurar-plank.sh
~/.local/bin/atajos-mac.sh
~/.local/bin/iniciar-compiz-mac
```

`~/.config/autostart/compiz-mac.desktop` llama a
`~/.local/bin/iniciar-compiz-mac`, que a su vez llama a
`iniciar-atajos-mac`, así que no hay que repetir estos pasos tras reiniciar.

## Comprobación rápida

```bash
# Los atajos están en la rama correcta
gsettings get org.gnome.desktop.wm.keybindings switch-to-workspace-right
# -> ['<Super>Right']

# El menú responde al toque de ⌘
python3 -u ~/.local/bin/menu-mac.py   # debe decir "escuchando Menu"
xdotool keydown --clearmodifiers Control_L && xdotool keyup --clearmodifiers Control_L

# Los viewports se mueven con Ctrl+flechas ( Super_L en X11 )
xdotool get_desktop_viewport
xdotool key --clearmodifiers Super_L+Right
xdotool get_desktop_viewport
```

Si `compizconfig - Error: Expected string value` aparece al arrancar, es un
fallo conocido del backend `gsettings` de CCSM; no afecta a los atajos, que se
aplican con `gsettings` y se comprueban con los comandos de arriba.
