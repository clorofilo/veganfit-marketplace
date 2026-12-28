# Estado de v0.1.1 (28-12-2026)

Versiones usadas: Claude Code 2.1.358, opencode 1.19.6, mcpb 2.1.2, Node 22 (lanzador también con 18), PowerShell 7.7.1,
Linux arm64.

«Servidor de prueba» = una copia del código real de `mcp_server` en `127.0.0.1`, con la base de datos falsa de sus tests.
No tocó Supabase.

## Probado de verdad

| Qué | Cómo | Resultado |
|---|---|---|
| Claude Code: instalar desde GitHub público | HOME vacío, sin credenciales, `claude plugin install veganfit-nutri --marketplace clorofilo/veganfit-marketplace -y` | Instalado; 1 skill y 1 MCP |
| Claude Code: carga en sesión | Servidor de prueba; arranque de `claude -p` con clave de API falsa | MCP `connected`, 31 tools, skill `veganfit-nutri:veganfit-nutri` |
| Claude Code: pedir el token al instalar | Sesión interactiva en tmux, HOME vacío, `/plugin install … --marketplace` y las dos órdenes, contra el servidor de prueba | Se abre la casilla, enmascara el token (deja ver los 6 últimos caracteres) y conecta |
| Claude Code: cancelar y cambiar el token | `/plugin configure`: vacío, token falso y token bueno | Sin token no hay MCP; el falso no conecta; el bueno sí |
| Claude Code: dónde queda el token (Linux) | Búsqueda en el HOME de prueba | `~/.claude/.credentials.json` (600), no en `settings.json` |
| Claude Code contra producción | Sin token y con token inventado | 401 con mensaje claro |
| opencode: `install-opencode.sh` | Terminal simulada: limpio, config existente, sin `jq`, JSON con comentarios, token mal formado y rechazado | Conecta, ve el skill, no muestra el token, no pisa lo ajeno |
| opencode: `curl … \| bash` público | Desde raw.githubusercontent.com con token inventado | Instala y avisa de que el token se rechaza |
| opencode: `install-opencode.ps1` | PowerShell 7 en Linux, limpio y con config existente | Igual que en bash |
| Lanzador de Claude Desktop | 10 pruebas (`tests/proxy.test.mjs`); extraído del `.mcpb`, contra el servidor de prueba y contra producción | 31 tools; 401 explicado |
| Release v0.1.0 | Descarga sin credenciales y `sha256sum -c SHA256SUMS`; contenido comparado con el repo | Coincide |
| `.mcpb` | `mcpb validate`, `info`, `unpack`; dos construcciones seguidas | Válido y reproducible byte a byte (sin firmar) |
| Clon limpio | `claude plugin validate`, `pack.py check`, pruebas del lanzador | Correcto (un aviso esperado: el plugin no fija `version`) |
| CI | GitHub Actions | En verde |

## No probado

- **Claude Desktop real** (Windows o macOS): instalar el `.mcpb`, la casilla del token, el Node que trae la aplicación y la
  subida del zip. Los nombres de menú del README salen de la documentación, no de haberlo visto.
- **claude.ai**: subida del zip.
- **ChatGPT**: nada. Según su documentación no puede conectarse hoy (ver [chatgpt.md](chatgpt.md)).
- **Windows y macOS** en general, y Windows PowerShell 5.1. Las órdenes del README para guardar el token no se han ejecutado.
- **Producción con un token válido** desde este repositorio: no he usado ningún token real. El administrador confirma que
  el MCP está desplegado (`veganfit-mcp:2`, con las 7 tools nuevas y macros obligatorios) y que ha comprobado
  `tools/list` con un token real.
- La casilla del token en la app de escritorio de Claude Code y en VS Code, y el llavero de macOS (según la
  documentación).
- Que un modelo real siga el skill y cargue un plan de principio a fin.

## Antes de dárselo a un nutricionista

1. Con un token real, probar «lista mis clientes» y cargar un plan a un cliente de prueba.
2. Probar la extensión en el ordenador de alguien con Claude Desktop.

## Decisiones

- La dirección es `https://veganfit.es/mcp/` **con barra final**: `/mcp` responde una redirección 301 de nginx.
- El lanzador de Claude Desktop usa `/mcp-json`, como el proxy de Python.
- Claude Code pide el token con `userConfig` (`sensitive`), sin variables de entorno.
- El instalador de opencode guarda el token en un fichero con permisos 600, para no depender de variables de entorno. El
  fragmento `opencode/opencode.json` sí usa `{env:VEGANFIT_TOKEN}`.
- Config de opencode en formato `mcp.<nombre>`, que entiende la 1.19.6; si ya usas `mcp.servers`, se respeta.
- `plugin.json` sin `version`: cada commit en `main` llega como actualización.
- Licencia propietaria breve. Commits con el correo `noreply` de GitHub.

## Mejoras posibles

- OAuth en el servidor: abriría ChatGPT y, previsiblemente, los conectores web de claude.ai.
