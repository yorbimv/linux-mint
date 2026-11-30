# Funciones compartidas por install.sh y scripts/steps/*.sh
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"

say()  { printf "\n\033[1;34m==> %s\033[0m\n" "$*"; }
note() { printf "    \033[2m%s\033[0m\n" "$*"; }
warn() { printf "\033[1;33m!  %s\033[0m\n" "$*"; }
ok()   { printf "\033[1;32m✓  %s\033[0m\n" "$*"; }

# ask "pregunta" → 0 si responde s/y (default: no)
ask() {
  local r; read -rp "$1 [s/N] " r
  [[ "$r" =~ ^[sSyY]$ ]]
}

need_root() { [ "$(id -u)" -eq 0 ] || { warn "Este paso necesita root: ejecútalo con sudo."; exit 1; }; }

# Espera a que se libere un bloqueo de apt (p. ej. mint-refresh-ca)
wait_lock() {
  local f="$1" max="${2:-900}" t=0
  while fuser "$f" >/dev/null 2>&1; do
    sleep 5; t=$((t+5))
    if [ "$t" -ge "$max" ]; then warn "Bloqueo persistente en $f"; return 1; fi
  done
}

apt_install() {
  wait_lock /var/lib/apt/lists/lock 1200 || true
  wait_lock /var/lib/dpkg/lock-frontend 1200 || true
  sudo apt-get -o DPkg::Lock::Timeout=900 -o Acquire::Retries=3 install -y "$@"
}

# link origen destino → symlink con respaldo
link() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [ -L "$dst" ] && [ "$(readlink "$dst")" = "$src" ]; then note "ya enlazado: $dst"; return; fi
  if [ -e "$dst" ] || [ -L "$dst" ]; then mv "$dst" "$dst.bak-$STAMP"; note "respaldo: $dst.bak-$STAMP"; fi
  ln -s "$src" "$dst"; note "$dst -> $src"
}

# Copia (no enlaza) preservando permisos y con respaldo
copy_cfg() {
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  [ -e "$dst" ] && cp -a "$dst" "$dst.bak-$STAMP" && note "respaldo: $dst.bak-$STAMP"
  install -Dm"${3:-644}" "$src" "$dst" && note "$dst"
}

have() { command -v "$1" >/dev/null 2>&1; }

# Prepara un montaje de nube oculto en ~/.nube/<nombre> y deja un enlace visible.
# GVFS no muestra montajes cuyo path contiene un directorio que empieza por punto,
# así las nubes dejan de aparecer en "Dispositivos" pero siguen siendo carpetas.
preparar_montaje_nube() {
  local visible="$1" hidden="$2"
  mkdir -p "$hidden"
  if [ -L "$visible" ] && [ "$(readlink "$visible")" = "$hidden" ]; then
    note "enlace ya configurado: $visible"
    return 0
  fi
  if have mountpoint && mountpoint -q "$visible" 2>/dev/null; then
    warn "$visible está montado; para el servicio antes de reprocesar"
    return 1
  fi
  if [ -e "$visible" ] || [ -L "$visible" ]; then
    if [ -d "$visible" ] && [ -z "$(ls -A "$visible" 2>/dev/null)" ]; then
      rmdir "$visible"
    else
      mv "$visible" "$visible.bak-$STAMP"
      note "respaldo: $visible.bak-$STAMP"
    fi
  fi
  ln -s "$hidden" "$visible"
  note "$visible -> $hidden"
}

# Añade una carpeta visible a los marcadores de Nemo (si no está ya).
nemo_bookmark() {
  local visible="$1" bm="$HOME/.config/gtk-3.0/bookmarks" uri
  mkdir -p "$(dirname "$bm")"
  [ -e "$bm" ] || : > "$bm"
  uri="file://$(python3 -c 'import sys,urllib.parse; print(urllib.parse.quote(sys.argv[1], safe="/"))' "$visible")"
  grep -Fxq "$uri" "$bm" 2>/dev/null || printf '%s\n' "$uri" >> "$bm"
  note "marcador: $uri"
}
