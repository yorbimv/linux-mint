#!/usr/bin/env bash
# Instala Claude Code con el instalador oficial nativo (sin sudo).
# Uso: bash scripts/apps/claude-code.sh
set -euo pipefail
source "$(dirname "$0")/../lib.sh"

say "Claude Code (CLI oficial)"

if have claude; then
  note "Ya instalado: $(claude --version 2>/dev/null | head -1)"
  note "Para actualizar, vuelve a ejecutar el instalador oficial:"
  note "  curl -fsSL https://claude.ai/install.sh | bash"
else
  echo "Descargando e instalando Claude Code..."
  curl -fsSL https://claude.ai/install.sh | bash
fi

if [ -x "$HOME/.local/bin/claude" ]; then
  note "Lanzador: ~/.local/bin/claude"
elif have claude; then
  note "Lanzador: $(command -v claude)"
fi
note "La primera vez pide iniciar sesión; las credenciales quedan en ~/.claude/."
ok "Claude Code listo. Se abre con: claude"
