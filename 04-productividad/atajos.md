# Atajos de teclado estilo macOS

La tecla **⌘ (Command)** del MacBook se reasignó a **Ctrl**, y **Option** a **AltGr**. A partir de ahí, Cinnamon usa atajos idénticos a macOS para las ventanas.

> Scripts: [`atajos-mac.sh`](../dotfiles/cinnamon/atajos-mac.sh) y [`atajos-mac-extra.sh`](../dotfiles/cinnamon/atajos-mac-extra.sh) · Paso: `08-cinnamon`

## Atajos de ventana

| Atajo            | Acción                                   | Clave de Cinnamon        |
| ---------------- | ---------------------------------------- | ------------------------ |
| `⌘Q`             | Cerrar la ventana activa                 | `close`                  |
| `⌘M` / `⌘H`      | Minimizar / ocultar                      | `minimize`               |
| `⌘⇧M`            | Maximizar / restaurar                    | `toggle-maximized`       |
| `⌘Tab`           | Cambiar de ventana                       | `switch-windows`         |
| `⌘⇧Tab`          | Cambiar de ventana hacia atrás            | `switch-windows-backward`|
| `⌘←` / `⌘→`      | Ventana a la mitad izquierda / derecha    | `push-tile-left/right`   |
| `⌘↑` / `⌘↓`      | Ventana arriba / abajo                    | `push-tile-up/down`      |

Los movimientos de ventana usan **solo ⌘**. La tecla física **Ctrl** quedó libre para cambiar de escritorio y para localizar el puntero.

## Escritorios

| Atajo                  | Acción                                |
| ---------------------- | ------------------------------------- |
| `Ctrl+←` / `Ctrl+→`    | Escritorio anterior / siguiente       |
| `Ctrl+Shift+←/→`       | Mover la ventana activa al escritorio anterior / siguiente |
| `⌘+Ctrl+←/→`           | Mover la ventana al monitor izquierdo / derecho |
| `⌘+Alt+←/→`            | Alternativa para cambiar de escritorio |

> En este equipo la tecla física **Ctrl** emite `Super`, así que `Ctrl+flechas` es en realidad `Super+flechas`. El intercambio `ctrl:swap_lwin_lctl` deja ⌘ como `Control`; por eso `⌘+flechas` mueve ventanas y `Ctrl+flechas` cambia de escritorio.
>
> La combinación antigua `⌘+Shift+Option+flechas` **no funcionaba** en este teclado: Option emite `ISO_Level3_Shift`, no `Alt`, y Cinnamon esperaba `Alt`. Por eso mover ventanas de escritorio usa `Ctrl+Shift+flechas`.

Se aplican con:

```bash
./dotfiles/cinnamon/atajos-mac.sh              # aplicar
./dotfiles/cinnamon/atajos-mac.sh --revertir   # volver a los de Cinnamon
```

Ver los valores actuales:

```bash
gsettings get org.cinnamon.desktop.keybindings.wm close
gsettings get org.cinnamon.desktop.keybindings.wm toggle-maximized
```

También se pueden editar gráficamente en `Menú → Preferencias → Teclado → Atajos → Ventanas`.

## ¿Por qué `⌘Tab` y no `Alt+Tab`?

Al hacer que **Option** funcione como **AltGr** (para escribir `@`, `#`, `€`… como en macOS), `Alt+Tab` deja de ser cómodo: Option izquierdo ya no es un Alt normal. Por eso el cambio de ventana se movió a `⌘Tab` (`Ctrl+Tab`).

## Atajos de edición (estándar)

| Atajo        | Acción                    |
| ------------ | ------------------------- |
| `⌘C` / `⌘V`  | Copiar / pegar            |
| `⌘X`         | Cortar                    |
| `⌘Z`         | Deshacer                  |
| `⌘⇧Z`        | Rehacer                   |
| `⌘A`         | Seleccionar todo          |
| `⌘F`         | Buscar                    |
| `⌘S`         | Guardar                   |
| `⌘P`         | Imprimir                  |
| `⌘N`         | Nueva ventana/documento   |
| `⌘W`         | Cerrar pestaña            |
| `⌘,`         | Preferencias (abre Ajustes de Cinnamon) |

> En macOS `⌘Q` cierra la **aplicación**; en Cinnamon cierra la **ventana**. Si tienes varias ventanas abiertas, se cierran una por una.

Los atajos de edición funcionan porque ⌘ emite `Control_L`: se probaron `⌘A` + `⌘C` en un campo de texto y el portapapeles devolvió el contenido seleccionado. En aplicaciones de escritorio no hace falta mapping adicional para `⌘C`, `⌘V`, `⌘Z`, `⌘⇧Z`, `⌘A`, `⌘S`, `⌘F`, `⌘P`, `⌘N` ni `⌘W`. La terminal tiene su propio mapeo (ver [Terminal](#terminal)).

## Archivos (Nemo)

| Atajo     | Acción                          |
| --------- | ------------------------------- |
| `⌘⌫`      | Mover a la papelera             |
| `Supr`    | Mover a la papelera (nativo)    |
| `⇧Supr`   | Borrar definitivamente (nativo) |

`⌘⌫` se añadió con un pequeño daemon de usuario: Nemo solo ata «Mover a la papelera» a `Supr` mediante un `GtkBindingSet` interno, y su archivo `accels/nemo` no puede ampliar esa acción. El daemon captura `Ctrl+BackSpace` **solo mientras Nemo tiene el foco** y envía `Supr`; al cambiar a otra aplicación libera la combinación, así que allí `Ctrl+⌫` sigue borrando palabras con normalidad.

```bash
./dotfiles/cinnamon/nemo-cmd-delete.sh              # activar
./dotfiles/cinnamon/nemo-cmd-delete.sh --revertir   # desactivar
```

- Scripts: [`nemo-cmd-delete.sh`](../dotfiles/cinnamon/nemo-cmd-delete.sh) y [`nemo-cmd-delete.py`](../dotfiles/cinnamon/nemo-cmd-delete.py).
- Dependencia: `python3-xlib` (ya incluida en [`paquetes/apt-extra.txt`](../paquetes/apt-extra.txt)).
- Autostart: `~/.config/autostart/nemo-cmd-delete.desktop`.
- No funciona en `nemo-desktop` (el escritorio); solo en ventanas del gestor de archivos.

## Atajos de escritorio estilo macOS (extra)

Estos no son internos de cada aplicación: los gestiona Cinnamon.

| Atajo                     | Acción                                 | Clave de Cinnamon          |
| ------------------------- | -------------------------------------- | -------------------------- |
| `⌘,`                      | Abrir Ajustes de Cinnamon              | atajo personalizado        |
| `⌘Espacio`                | Alternar la vista de aplicaciones      | `switch-to-workspace-down` |
| `⌘ + acento grave`        | Ventanas de la misma aplicación        | `switch-group`             |
| `⌘⇧ + acento grave`       | Ventanas de la misma app (hacia atrás) | `switch-group-backward`    |
| `⌘⇧3`                     | Captura de pantalla completa           | atajo personalizado        |
| `⌘⇧4`                     | Captura de un área                     | atajo personalizado        |
| `⌘⌥Esc`                   | Monitor del sistema (forzar salida)    | atajo personalizado        |

Las capturas se guardan en `~/Imágenes/Capturas`.

> `⌘Espacio` se añadió al atajo nativo del WM: en Cinnamon `switch-to-workspace-down` llama a `Main.overview.toggle()`. Con un atajo personalizado solo se abría la vista, porque su buscador capturaba Espacio y no permitía cerrarla.

Se aplican con:

```bash
./dotfiles/cinnamon/atajos-mac-extra.sh              # aplicar
./dotfiles/cinnamon/atajos-mac-extra.sh --revertir   # volver a Cinnamon
```

## Terminal

La tecla física `⌘` emite `Control_L`, así que los atajos de Terminal.app se configuran como `Ctrl+…` en GNOME Terminal. Se aplican con `./dotfiles/cinnamon/atajos-mac-extra.sh`.

### Ventanas y pestañas

| Atajo                    | Acción                          |
| ------------------------ | ------------------------------- |
| `⌘N`                     | Nueva ventana                   |
| `⌘T`                     | Nueva pestaña                   |
| `⌘W`                     | Cerrar pestaña                  |
| `⌘⇧W`                    | Cerrar ventana                  |
| `⌘1`–`⌘8`                | Ir a la pestaña 1–8             |
| `⌘9`                     | Ir a la última pestaña          |
| `⌘Pag↑` / `⌘Pag↓`        | Pestaña anterior / siguiente    |

### Búsqueda y scrollback

| Atajo                    | Acción                          |
| ------------------------ | ------------------------------- |
| `⌘F`                     | Buscar en el scrollback         |
| `⌘G`                     | Buscar siguiente                |
| `⌘⇧G`                    | Buscar anterior                 |
| `⌘⇧K`                    | Limpiar el scrollback           |

### Otras acciones

| Atajo                    | Acción                          |
| ------------------------ | ------------------------------- |
| `⌘⇧,`                    | Preferencias de la terminal     |
| `⌘⇧A`                    | Seleccionar todo                |
| `⌘⇧P`                    | Imprimir                        |
| `⌘⇧S`                    | Exportar el texto               |
| `⌃⌘F`                    | Pantalla completa               |
| `⌘+` / `⌘-` / `⌘0`       | Fuente: aumentar / reducir / normal |

### Shell (readline)

| Atajo                    | Acción                          |
| ------------------------ | ------------------------------- |
| `⌘C`                     | Interrumpir el comando          |
| `⌘D`                     | Cerrar la terminal (EOF)        |
| `⌘L`                     | Limpiar la pantalla             |
| `⌘K`                     | Borrar del cursor al final      |
| `⌘U`                     | Borrar del cursor al inicio     |
| `⌘A` / `⌘E`              | Inicio / final de la línea      |
| `⌘R`                     | Buscar en el historial          |
| `Ctrl+C` / `Ctrl+V`      | Copiar / pegar en la terminal   |

> `⌘` y `Ctrl` comparten modificador físico (`Control_L`), así que los atajos de Terminal.app tienen prioridad sobre readline cuando coinciden. Por eso las acciones que chocaban se movieron a `⌘⇧…`: limpiar scrollback (`⌘⇧K`), preferencias (`⌘⇧,`), seleccionar todo (`⌘⇧A`), imprimir (`⌘⇧P`) y exportar (`⌘⇧S`). Copiar y pegar quedan en `Ctrl+C` / `Ctrl+V` físicos porque `⌘C` debe seguir interrumpiendo comandos. Se usa `⌘Pag↑` / `⌘Pag↓` para cambiar de pestaña porque en teclado español `[` y `]` requieren AltGr. GNOME Terminal no tiene paneles divididos, así que `⌘D` no se puede adaptar; la pantalla completa pasa de `F11` a `⌃⌘F`.

## Escritorio y sistema

| Atajo             | Acción                             |
| ----------------- | ---------------------------------- |
| `Toque ⌘`         | Abrir / cerrar el menú (xcape)     |
| `Ctrl` (solo)     | Localizar el puntero (círculo)     |
| `Super+E`         | Abrir el gestor de archivos (Nemo) |
| `Super+L`         | Bloquear la sesión                 |
| `Super+D`         | Mostrar el escritorio              |
| `Ctrl+Alt+Esc`    | Reiniciar Cinnamon                 |
| `Ctrl+Alt+Supr`   | Cerrar sesión / apagar             |
| `Impr Pant`       | Captura de pantalla                |

## Un toque de ⌘ abre el menú (xcape)

El intercambio `ctrl:swap_lwin_lctl` hace que:

- la tecla física **⌘** emita `Control_L`;
- la tecla física **Ctrl** emita `Super_L`.

Cinnamon solo acepta `Super` como tecla del menú, así que sin ayuda el menú se abriría con la tecla física **Ctrl**, no con ⌘. La solución usa la tecla **Menu** y **xcape**:

```bash
sudo apt-get install -y xcape
xcape -e 'Control_L=Menu'
gsettings set org.cinnamon.muffin locate-pointer-key "['Super_L']"
gsettings set org.cinnamon.desktop.peripherals.mouse locate-pointer true
```

- **Toque de ⌘** → envía `Menu` → abre/cierra el menú.
- **Mantener ⌘** + otra tecla → sigue siendo `Ctrl` → `⌘C`, `⌘V`, `⌘Q` funcionan igual.
- **Ctrl físico solo** → `Super_L` → muestra el círculo de **localizar el puntero** y **no** abre el menú.

`atajos-mac.sh` también pone la tecla del menú del applet en `Menu`, porque `Control_L` y `Super_R` no funcionan como atajo del menú. Instala xcape y crea el autostart `~/.config/autostart/xcape-cmd-menu.desktop` para que arranque con la sesión. Para desactivarlo:

```bash
./dotfiles/cinnamon/atajos-mac.sh --revertir
```

## Símbolos con Option (AltGr)

| Combinación | Símbolo | Combinación | Símbolo |
| ----------- | ------- | ----------- | ------- |
| `⌥1`        | `\|`    | `⌥2`        | `@`     |
| `⌥3`        | `#`     | `⌥4`        | `¢`     |
| `⌥5`        | `∞`     | `⌥e`        | `€`     |
| `⌥'`        | `´`     | `⌥+`        | `±`     |

El resto del mapa está en [`dotfiles/xkb/es-mac-variant.xkb`](../dotfiles/xkb/es-mac-variant.xkb) y se explica en [06 · Teclado](../06-hardware-macbook/teclado-mac.md).

## Si algo no responde

1. Comprueba que el teclado está en `es+mac`:

   ```bash
   setxkbmap -query
   gsettings get org.cinnamon.desktop.input-sources sources
   ```

2. Reaplica los atajos:

   ```bash
   ./dotfiles/cinnamon/atajos-mac.sh
   ```

3. Reinicia Cinnamon: `cinnamon --replace &`.
