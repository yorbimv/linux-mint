# 02 · Aplicaciones

Todo lo que está instalado fuera de lo que trae Linux Mint de fábrica. El paso `09-apps` de `install.sh` reproduce esta sección.

## Resumen

| Aplicación          | Versión        | Origen                          |
| ------------------- | -------------- | ------------------------------- |
| Brave Browser       | 1.99.55        | repo apt oficial de Brave       |
| Firefox             | 159.0.1        | repos de Linux Mint             |
| Google Chrome       | 158.0.8127.88  | `.deb` oficial de Google extraído en `~/.local` (sin sudo) |
| Visual Studio Code  | 1.146.0        | repo apt oficial de Microsoft   |
| Thunderbird         | 153.6.0esr     | repos de Linux Mint             |
| RustDesk            | 1.5.3          | `.deb` oficial de GitHub        |
| guvcview (cámara)   | 2.0.8          | `.deb` de Ubuntu extraído en `~/.local` (sin sudo) |
| Celluloid           | 0.21           | repos de Linux Mint             |
| Drawing             | —              | repos de Linux Mint             |
| Xviewer / Pix       | —              | repos de Linux Mint             |
| Xed / Xreader       | —              | repos de Linux Mint             |
| File Roller         | —              | repos de Linux Mint             |
| Timeshift           | 25.12.4        | repos de Linux Mint             |
| Hypnotix            | —              | repos de Linux Mint             |
| Warpinator          | —              | repos de Linux Mint             |
| Web App Manager     | —              | repos de Linux Mint             |

Casi todo viene de `apt` o de un `.deb` oficial. Google Chrome usa el **`.deb` oficial de Google** extraído en `~/.local` (sin sudo, porque aquí el diálogo de contraseña no responde). No hay apps **Flatpak** ni **Snap** instaladas.

## Brave Browser

Se instaló desde el repositorio oficial (así se actualiza solo con `apt`):

```bash
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://brave-browser-apt-release.s3.brave.com/brave-browser-archive-keyring.gpg \
  | sudo tee /etc/apt/keyrings/brave-browser-archive-keyring.gpg >/dev/null
echo "deb [signed-by=/etc/apt/keyrings/brave-browser-archive-keyring.gpg arch=amd64] https://brave-browser-apt-release.s3.brave.com/ stable main" \
  | sudo tee /etc/apt/sources.list.d/brave-browser-release.list
sudo apt-get update && sudo apt-get install -y brave-browser
```

- La clave y el `.list` están guardados en [`paquetes/brave-browser-release.list`](../paquetes/brave-browser-release.list).
- Script completo: [`scripts/apps/brave.sh`](../scripts/apps/brave.sh).
- Es el **navegador predeterminado** del sistema.
- Perfil sincronizado con la cuenta de Brave; extensiones y marcadores se recuperan al iniciar sesión.

Verificación:

```bash
brave-browser --version
apt-cache policy brave-browser
```

## Firefox

```bash
sudo apt-get install -y firefox firefox-locale-es firefox-locale-en
```

- Se mantiene como navegador secundario (cuentas de trabajo, perfiles aislados).
- El idioma de la interfaz se cambia en `about:preferences → General → Language`.

## Google Chrome (oficial)

Se usa el **`.deb` oficial de Google** (`google-chrome-stable`), descargado de `dl.google.com` y extraído en `~/.local/chrome-deb` con `dpkg-deb -x`. Es el binario de Google, sin envoltorios de terceros y sin sudo:

```bash
# 1) descargar el .deb oficial
wget -P ~/Descargas https://dl.google.com/linux/direct/google-chrome-stable_current_amd64.deb

# 2) instalarlo/actualizarlo en ~/.local
bash scripts/apps/chrome.sh
# o indicando otra ruta:
bash scripts/apps/chrome.sh ~/Descargas/google-chrome-stable_current_amd64.deb
```

- Versión instalada: `158.0.8127.88` (paquete `google-chrome-stable-158.0.8127.88-1`).
- Script: [`scripts/apps/chrome.sh`](../scripts/apps/chrome.sh). Comprueba que el paquete sea `google-chrome-stable`, extrae el `.deb`, crea el lanzador, los iconos y el menú.
- Binario: `~/.local/chrome-deb/opt/google/chrome/chrome`; wrapper en `~/.local/bin/google-chrome` (también `google-chrome-stable`).
- Lanzador del menú: `~/.local/share/applications/google-chrome.desktop`, con el icono oficial de Chrome instalado en `~/.local/share/icons/hicolor`.
- Las dependencias ya están en el sistema (los paquetes `t64` de Linux Mint 22 proporcionan `libasound2`, `libgtk-3-0`, etc.).
- Para actualizar: descargar un `.deb` nuevo y repetir el script (con Chrome cerrado). El perfil se guarda en `~/.config/google-chrome`.
- El navegador predeterminado sigue siendo Brave. Si quieres cambiarlo: `xdg-settings set default-web-browser google-chrome.desktop`.

Verificación:

```bash
google-chrome --version
# Google Chrome 158.0.8127.88
```

### Instalación apt (opcional, con sudo)

Si más adelante funciona el diálogo de contraseña, se puede pasar al repositorio apt oficial y actualizar con `apt`:

```bash
sudo install -d -m 0755 /etc/apt/keyrings
curl -fsSL https://dl.google.com/linux/linux_signing_key.pub \
  | sudo gpg --dearmor -o /etc/apt/keyrings/google-chrome.gpg
echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main" \
  | sudo tee /etc/apt/sources.list.d/google-chrome.list
sudo apt-get update && sudo apt-get install -y google-chrome-stable
```

La clave oficial tiene la huella `EB4C 1BFD 4F04 2F6D DDCC EC91 7721 F63B D38B 4796`.

### Alternativa Flatpak (descartada)

Antes se probó `com.google.Chrome` de Flathub: es un envoltorio comunitario **no verificado por Google** y se desinstaló al quedar operativo el `.deb`. El script de respaldo sigue en [`scripts/apps/chrome-flatpak.sh`](../scripts/apps/chrome-flatpak.sh) y el inventario en [`paquetes/flatpak.txt`](../paquetes/flatpak.txt). Para abrirlo sin instalarlo: `flatpak run com.google.Chrome`.

## Visual Studio Code

Editor estable desde el repositorio oficial de Microsoft (se actualiza con `apt`):

```bash
sudo bash scripts/apps/vscode.sh
```

- Clave en `/etc/apt/keyrings/packages.microsoft.gpg`, con huella `BC52 8686 B50D 79E3 39D3 721C EB3E 94AD BE12 29CF`.
- Repositorio en `/etc/apt/sources.list.d/vscode.list` (copia en [`paquetes/vscode.list`](../paquetes/vscode.list)).
- Paquete `code`; lanzador `com.microsoft.VSCode.desktop`.
- Se abre desde el menú como **Visual Studio Code** o con `code` en la terminal.

Verificación:

```bash
code --version
apt-cache policy code
```

## RustDesk

No viene de un repositorio apt: se instala desde el `.deb` oficial de GitHub para tener siempre la última versión.

```bash
sudo bash scripts/apps/rustdesk.sh
```

Instalación, servicio, ajustes de vídeo y diagnóstico en [07 · RustDesk](../07-rustdesk/).

## Cámara FaceTime HD (guvcview)

La cámara integrada `05ac:8509` funciona con el driver `uvcvideo`: `/dev/video0` es la captura real y `/dev/video1` solo lleva metadatos (no imagen). Para verla se usa **guvcview**, que aparece en el menú como **guvcview (Cámara)**.

```bash
bash scripts/apps/guvcview.sh
```

- Se instala en `~/.local/bin` **sin sudo**, igual que los clientes de nube: `apt-get download` + `dpkg-deb -x`, con `LD_LIBRARY_PATH="$HOME/.local/lib"` en el wrapper.
- Dependencias que hubo que añadir a mano: `libguvcview-2.1-2t64`, `libgsl27` (`libgsl.so.27`), `libgslcblas0` (`libgslcblas.so.0`) y `v4l-utils` (`v4l2-ctl`).
- El lanzador usa `-d /dev/video0 -a none`. El `-a none` evita los errores de JACK/ALSA ("*jack server is not running*"); la cámara no lleva micrófono útil en este modelo.
- **No abrir dos instancias a la vez**: el wrapper detecta una instancia activa y levanta su ventana en vez de lanzar otro proceso (un segundo proceso dejaba el device ocupado y terminaba en segfault). Para cerrarla: `pkill -x guvcview-bin`.
- Se descartó **Cheese**: arrastra demasiadas dependencias (Clutter, GStreamer, `libcheese*`) para instalarlo sin sudo.

### Verificar

```bash
~/.local/bin/guvcview --version
~/.local/bin/v4l2-ctl -d /dev/video0 --info | grep -E 'Driver name|Card type'
```

También se puede probar la captura sin GUI:

```bash
LD_LIBRARY_PATH="$HOME/.local/lib" ~/.local/bin/v4l2-ctl -d /dev/video0 \
  --set-fmt-video=width=640,height=480,pixelformat=YUYV \
  --stream-mmap --stream-count=3 --stream-to=/tmp/frame.yuyv
```

Si el archivo pesa ~1.8 MB y los bytes no son todos cero, el sensor está capturando bien.

### Si no aparece en el menú

Cinnamon cachea la lista de aplicaciones: `Ctrl+Alt+Esc` o `cinnamon --replace &`. El lanzador está en `~/.local/share/applications/guvcview.desktop`.

## Utilidades del sistema

| Paquete            | Para qué sirve                                  |
| ------------------ | ----------------------------------------------- |
| `7zip`             | Comprimir/descomprimir `.7z`, `.zip`, `.rar`    |
| `file-roller`      | Abrir comprimidos desde Nemo                    |
| `baobab`           | Ver qué ocupa espacio en el disco               |
| `bulky`            | Renombrar muchos archivos a la vez              |
| `exfat-fuse` + `exfatprogs` | Tarjetas SD y USB en exFAT              |
| `ntfs-3g`          | Discos y USB en NTFS (Windows)                  |
| `ffmpegthumbnailer`| Miniaturas de vídeo en Nemo                     |
| `timeshift`        | Instantáneas del sistema                        |
| `warpinator`       | Compartir archivos con otros equipos en la LAN  |
| `webapp-manager`   | Convertir sitios web en "apps" del menú         |
| `neofetch`         | Resumen del sistema en la terminal              |

La lista completa está en [`paquetes/apt-extra.txt`](../paquetes/apt-extra.txt) y se instala con:

```bash
sudo apt-get install -y $(grep -vE '^\s*(#|$)' paquetes/apt-extra.txt | tr '\n' ' ')
```

## Multimedia

- **Celluloid** — reproductor basado en MPV. Es el predeterminado para vídeo.
- **Hypnotix** — listas IPTV; no trae canales, se añaden listas M3U.
- **Drawing** — editor de imágenes sencillo para capturas y anotaciones.
- **Xviewer / Pix** — visor de fotos (Xviewer es el predeterminado para abrir imágenes).

## Añadir una aplicación nueva

1. Si está en los repos: `sudo apt-get install -y paquete` y añádela a `paquetes/apt-extra.txt`.
2. Si es un `.deb` oficial: crea un script en `scripts/apps/` siguiendo `brave.sh` o `rustdesk.sh` (descarga, verifica, `apt-get install -y ./archivo.deb`).
3. Si es Flatpak: instálalo y luego `flatpak list --app --columns=application,version > paquetes/flatpak.txt`.
4. Documenta la app en esta página y ejecuta `./scripts/guardar.sh`.

> Si la app recién instalada no aparece en el menú, Cinnamon conserva la lista de aplicaciones en memoria. Recarga el escritorio con `cinnamon --replace &` (o `Ctrl+Alt+Esc`); las ventanas abiertas se mantienen.

## Nube

- **[Google Drive y OneDrive](nube.md)** — montajes reales en `~/.nube/...` y enlaces visibles en `~/`, instalados sin sudo con rclone; aparecen como carpetas en Nemo, con icono de Drive/OneDrive, indicador de sincronización en el panel y sin sección «Dispositivos».
- **[Cámara FaceTime HD](#cámara-facetime-hd-guvcview)** — visor guvcview y `v4l2-ctl` en `~/.local`, sin sudo.

## Siguiente paso

[03 · Dev Environment](../03-dev-environment/) → git, GitHub CLI y OpenCode.
