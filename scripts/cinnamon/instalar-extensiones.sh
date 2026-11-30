#!/usr/bin/env bash
# Instala las 5 extensiones de Cinnamon usadas en este equipo.
# Fuentes oficiales; se copia la carpeta de la extensión tal cual y se asegura
# que metadata.json acepte Cinnamon 6.6.
# Uso: bash scripts/cinnamon/instalar-extensiones.sh
set -euo pipefail
source "$(dirname "$0")/../lib.sh"

EXT_DIR="$HOME/.local/share/cinnamon/extensions"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

EXTENSIONS=(
  "CinnamonBurnMyWindows@klangman|https://github.com/klangman/CinnamonBurnMyWindows"
  "CinnamonMagicLamp@klangman|https://github.com/klangman/CinnamonMagicLamp"
  "Desktop-Cube-Reloaded@klangman|https://github.com/klangman/Desktop-Cube-Reloaded"
  "mouse-click-effects@anaximeno|https://github.com/anaximeno/mouse-click-effects"
  "compiz-windows-effect@hermes83.github.com|https://github.com/linuxmint/cinnamon-spices-extensions"
)

parchear_metadata() {
  python3 - "$1" <<'PY'
import json, sys
p = sys.argv[1]
with open(p, encoding="utf-8") as f:
    data = json.load(f)
versions = data.setdefault("cinnamon-version", [])
if "6.6" not in versions:
    versions.append("6.6")
with open(p, "w", encoding="utf-8") as f:
    json.dump(data, f, indent=4, ensure_ascii=False)
PY
}

for entry in "${EXTENSIONS[@]}"; do
  uuid="${entry%%|*}"
  url="${entry#*|}"
  dest="$EXT_DIR/$uuid"

  if [ -d "$dest" ]; then
    note "Ya instalada, se conserva: $uuid"
  else
    echo "Descargando $uuid desde $url ..."
    rm -rf "$TMP/repo"
    git clone --depth 1 "$url" "$TMP/repo" >/dev/null
    src="$(find "$TMP/repo" -type d -name "$uuid" -print -quit)"
    [ -n "$src" ] || { warn "No se encontró $uuid en $url"; exit 1; }
    mkdir -p "$EXT_DIR"
    cp -a "$src" "$dest"
    note "Instalada: $dest"
  fi

  [ -f "$dest/metadata.json" ] && parchear_metadata "$dest/metadata.json"
done

ok "Extensiones listas."
