# Claude Code

[Claude Code](https://claude.ai/code) es el CLI de IA de Anthropic para trabajar desde la terminal: lee el repositorio, ejecuta comandos, edita archivos y mantiene el contexto de la sesión.

## Instalación

Se usa el instalador oficial nativo, **sin sudo** y sin Node:

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

O desde el repo:

```bash
bash scripts/apps/claude-code.sh
```

- Versión instalada: `2.1.337`.
- Binario: `~/.local/bin/claude` → `~/.local/share/claude/versions/2.1.337`.
- `~/.local/bin` ya está en el `PATH` mediante `~/.profile`.
- No crea un servicio ni se inicia solo: es un comando de terminal.

Comprobar:

```bash
claude --version
# 2.1.337 (Claude Code)
```

## Primer uso

```bash
cd ~/Documentos/GitHub/linux-mint
claude
```

La primera vez abre el flujo de inicio de sesión en el navegador. Las credenciales se guardan en `~/.claude/.credentials.json` con permisos privados y **no se versionan** en este repo.

## Datos y configuración

| Ruta                              | Contenido                                  |
| --------------------------------- | ------------------------------------------ |
| `~/.local/bin/claude`             | Enlace al binario activo                   |
| `~/.local/share/claude/versions/` | Versiones instaladas                       |
| `~/.claude/`                      | Sesiones, plugins, caché y credenciales    |

No hay archivos de Claude Code en `dotfiles/` a propósito: la configuración y las credenciales son personales.

## Actualizar

Vuelve a ejecutar el instalador oficial; descarga la última versión y actualiza el enlace:

```bash
curl -fsSL https://claude.ai/install.sh | bash
claude --version
```

## Problemas

| Síntoma                        | Solución                                                   |
| ------------------------------ | ---------------------------------------------------------- |
| `claude: command not found`    | Abre una terminal nueva o revisa `PATH`; el binario está en `~/.local/bin` |
| No inicia sesión               | Comprueba internet y vuelve a ejecutar `claude`            |
| Quieres borrar la instalación  | `rm -f ~/.local/bin/claude` y `rm -rf ~/.local/share/claude` (las credenciales quedan en `~/.claude/`) |
