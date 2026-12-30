# Estado de v0.5.0 (30-12-2026)

Versiones usadas: Claude Code 2.1.358, opencode 1.19.6, mcpb 2.1.2, Node 22, PowerShell 7.7.1, Linux arm64.

## Novedad de la 0.5.0: el plugin se llama `veganfit`

Cambio incompatible: `veganfit-nutri` → `veganfit` (los skills y los zips conservan su nombre). Pasos para quien lo tenía:
[README](../README.md). `marketplace.json` declara `"renames": { "veganfit-nutri": "veganfit" }`; **no lo quites**, es
historial que sigue haciendo falta.

Probado con Claude Code 2.1.358 en un HOME temporal, con un *marketplace* local: con la 0.4.0 instalada, tras
`marketplace update` la configuración pasa a `veganfit@veganfit` y en el siguiente arranque se instala y carga los tres
skills. Queda la carpeta antigua en la caché, sin cargarse. No probado: desde GitHub, si se conserva la sesión OAuth
(el servidor pasa a llamarse `plugin:veganfit:veganfit`), ni Claude Desktop y claude.ai.

## Novedad de la 0.4.0: clientes y más tareas

- Tercer skill, `veganfit-cliente`, en el plugin, en `dist/veganfit-cliente-skill.zip` y en los instaladores de opencode.
  El plugin conservaba entonces el nombre `veganfit-nutri` (renombrado en la 0.5.0).
- `veganfit-nutri` y `veganfit-rutinas` actualizados: sesiones de entrenamiento y series en nombre del cliente, comidas,
  cobros y plan, pagos editables, catálogo de platos, progreso, clientes, recetas y equivalencias, registro de accesos y
  `what_can_i_do`.
- Las herramientas están en el servidor (unas 100, según rol); no se ha llamado a ninguna desde este repositorio.

Probado el 30-12-2026: los tres zips (`pack.py check`), `claude plugin validate`, los instaladores en bash y PowerShell y
el lanzador. No probado: conexión con una cuenta de cliente, ni ningún flujo de los skills con un modelo real. Las tablas de
más abajo son de la 0.2.0.

## Novedad de la 0.3.1: actualizaciones

La vía recomendada en Claude es el plugin desde el *marketplace*, que puede actualizarse solo:

- **Claude Code:** `/plugin` → **Marketplaces** → `veganfit` → **Enable auto-update**.
- **Claude Desktop y claude.ai (Cowork):** **Plugins** → **Add** → **Add marketplace** →
  `clorofilo/veganfit-marketplace`, instalar `veganfit` y activar **Sync automatically** (o **Check for updates**).

No se actualizan solos: los zips subidos en claude.ai (volver a subirlos), el `.mcpb` (descargar y reinstalar) ni opencode
(repetir el instalador). Los pasos salen de la documentación de Claude consultada en 2026; **no se han probado con las
aplicaciones reales**. Los skills, el conector y los instaladores no cambian respecto a la 0.3.0.

## Mantenimiento

No pongas `version` en `plugins/veganfit/.claude-plugin/plugin.json` ni en la entrada del plugin en
`.claude-plugin/marketplace.json`. Sin ella, la versión es el SHA del commit y cada *push* a `main` cuenta como versión
nueva. Si algún día se pone, **hay que subirla en cada cambio** o nadie recibirá la actualización.

La `version` de `desktop/manifest.json` es solo la del `.mcpb` y las *releases*; no afecta al plugin.

## Novedad de la 0.3.0: rutinas de entrenamiento

Segundo skill, `veganfit-rutinas`, en el plugin, en `dist/veganfit-rutinas-skill.zip` y en los instaladores de opencode;
`veganfit-nutri` remite a él para los entrenamientos. Las herramientas están en el servidor, ya desplegadas (no se ha
llamado a ninguna desde este repositorio).

Probado el 29-12-2026 con Claude Code 2.1.358 y PowerShell 7.5.4: los dos zips (`pack.py check`), `claude plugin validate`,
instalar el plugin en un HOME temporal (aparecen los dos skills), los instaladores en bash y PowerShell, el lanzador,
`shellcheck`. Lo que sigue en las tablas es de la 0.2.0 y no se ha repetido contra producción.

## Probado de verdad contra producción (sin iniciar sesión)

| Qué | Cómo | Resultado |
|---|---|---|
| Endpoints OAuth | `curl` a `/mcp` y a los dos `/.well-known/` | 401 con `resource_metadata`; metadatos con DCR, CIMD y S256 |
| Claude Code: plugin | HOME temporal, instalar y `claude mcp list` | `! Needs authentication`, no error |
| Claude Code: `/mcp` | Sesión interactiva en tmux, con clave de API falsa | `needs sign-in`, con la opción **Authenticate** |
| Claude Code: inicio de sesión | `claude mcp login … --no-browser` y abrir la URL | Usa CIMD; HTTP 200 con el login de VeganFit |
| opencode | HOME temporal, `opencode mcp list` y `mcp auth` | `needs authentication`; registro dinámico; login de VeganFit |

**Cliente OAuth de cada aplicación** (el servidor admite CIMD y DCR):

| Aplicación | Cliente OAuth | Comprobado |
|---|---|---|
| Claude Desktop y claude.ai | CIMD por defecto; se puede cambiar a DCR en el conector | CIMD, en Claude Desktop |
| Claude Code (plugin) | CIMD, automático | Hasta el login |
| opencode | DCR | Hasta el login |
| ChatGPT | CIMD por defecto según OpenAI; DCR si lo elige quien crea el plugin | No |

La prueba de opencode dejó un cliente registrado sin sesión en producción (nombre «OpenCode»).

## Probado fuera de producción

- **Flujo OAuth completo** (registro, login, consentimiento, canje, herramientas, refresco): en el e2e del repositorio del
  servidor, con la librería cliente `mcp` 1.30.0 y un Auth falso. No con estas aplicaciones ni desde este repositorio.
- Instaladores de opencode en bash y PowerShell 7: OAuth en limpio, modo token y paso de token a OAuth sin tocar el resto
  (`tests/install.test.sh`).
- Lanzador del `.mcpb`: `tests/proxy.test.mjs`. `claude plugin validate`, `shellcheck`.

## No probado

- **Conexión real desde claude.ai, el móvil o ChatGPT.** Los pasos salen de la documentación. En Claude Desktop, el
  conector con CIMD sí funciona.
- Añadir el *marketplace*, la actualización automática y *Check for updates*, en cualquier aplicación.
- **Iniciar sesión hasta el final** desde Claude Code u opencode: no he usado ninguna cuenta ni contraseña. No se sabe si
  la vuelta a la aplicación funciona en todos los navegadores (ver riesgo de `form-action` en el informe del servidor).
- Cargar un plan o una rutina con un modelo real siguiendo los skills.
- Windows y macOS, Windows PowerShell 5.1, Safari y Firefox.
- La orden con token de `claude mcp add` de [token-alternativo.md](token-alternativo.md) contra producción con un token
  válido.

## Antes de dárselo a un nutricionista o a un cliente

1. Instalar el plugin desde el *marketplace* en claude.ai y conectar con una cuenta de prueba de nutricionista, «lista mis clientes», cargar un plan de prueba y asignar una rutina
   de prueba.
2. Lo mismo desde Claude Code, y desde ChatGPT si alguien usa un plan de empresa.
3. Con una cuenta de prueba de cliente: «¿qué puedo hacer en VeganFit?», apuntar y borrar una comida y una serie.

## Decisiones

- La dirección es `https://veganfit.es/mcp`, **sin barra**: es el recurso que anuncia el servidor.
- El plugin no lleva cabecera ni `userConfig`, y no necesita ningún campo `oauth`: Claude Code se identifica solo (CIMD).
- opencode: OAuth por defecto; `VEGANFIT_MODE=token` para el token. El instalador no lanza `opencode mcp auth` por su
  cuenta ni borra un token antiguo: lo avisa.
- El `.mcpb` sigue usando token y `/mcp-json`; es la alternativa.
- Vía recomendada: el plugin del *marketplace*. Zips, `.mcpb` y opencode quedan como alternativas, de actualización manual.
- `plugin.json` sin `version`: cada commit en `main` llega como actualización (ver [Mantenimiento](#mantenimiento)).
- Desactivar una cuenta o cambiar la contraseña no cierra las sesiones OAuth: hay que usar `revoke-sessions`.
