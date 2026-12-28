# Estado de v0.2.0 (28-12-2026)

Versiones usadas: Claude Code 2.1.358, opencode 1.19.6, mcpb 2.1.2, Node 22, PowerShell 7.7.1, Linux arm64.

## Probado de verdad contra producción (sin iniciar sesión)

| Qué | Cómo | Resultado |
|---|---|---|
| Endpoints OAuth | `curl` a `/mcp` y a los dos `/.well-known/` | 401 con `resource_metadata`; metadatos con DCR, CIMD y S256 |
| Claude Code: plugin | HOME temporal, instalar y `claude mcp list` | `! Needs authentication`, no error |
| Claude Code: `/mcp` | Sesión interactiva en tmux, con clave de API falsa | `needs sign-in`, con la opción **Authenticate** |
| Claude Code: inicio de sesión | `claude mcp login … --no-browser` y abrir la URL | Usa CIMD; HTTP 200 con el login de VeganFit |
| opencode | HOME temporal, `opencode mcp list` y `mcp auth` | `needs authentication`; registro dinámico; login de VeganFit |

La prueba de opencode dejó un cliente registrado sin sesión en producción (nombre «OpenCode»).

## Probado fuera de producción

- **Flujo OAuth completo** (registro, login, consentimiento, canje, herramientas, refresco): en el e2e del repositorio del
  servidor, con la librería cliente `mcp` 1.30.0 y un Auth falso. No con estas aplicaciones ni desde este repositorio.
- Instaladores de opencode en bash y PowerShell 7: OAuth en limpio, modo token y paso de token a OAuth sin tocar el resto
  (`tests/install.test.sh`).
- Lanzador del `.mcpb`: `tests/proxy.test.mjs`. `claude plugin validate`, `shellcheck`.

## No probado

- **Conexión real desde claude.ai, Claude Desktop, el móvil o ChatGPT.** Los pasos salen de la documentación.
- **Iniciar sesión hasta el final** desde Claude Code u opencode: no he usado ninguna cuenta ni contraseña. No se sabe si
  la vuelta a la aplicación funciona en todos los navegadores (ver riesgo de `form-action` en el informe del servidor).
- Cargar un plan con un modelo real siguiendo el skill.
- Windows y macOS, Windows PowerShell 5.1, Safari y Firefox.
- La orden con token de `claude mcp add` de [token-alternativo.md](token-alternativo.md) contra producción con un token
  válido.

## Antes de dárselo a un nutricionista

1. Conectar desde claude.ai con una cuenta de prueba de nutricionista, «lista mis clientes» y cargar un plan de prueba.
2. Lo mismo desde Claude Code, y desde ChatGPT si alguien usa un plan de empresa.

## Decisiones

- La dirección es `https://veganfit.es/mcp`, **sin barra**: es el recurso que anuncia el servidor.
- El plugin no lleva cabecera ni `userConfig`, y no necesita ningún campo `oauth`: Claude Code se identifica solo (CIMD).
- opencode: OAuth por defecto; `VEGANFIT_MODE=token` para el token. El instalador no lanza `opencode mcp auth` por su
  cuenta ni borra un token antiguo: lo avisa.
- El `.mcpb` sigue usando token y `/mcp-json`; es la alternativa.
- `plugin.json` sin `version`: cada commit en `main` llega como actualización.
- Desactivar una cuenta o cambiar la contraseña no cierra las sesiones OAuth: hay que usar `revoke-sessions`.
