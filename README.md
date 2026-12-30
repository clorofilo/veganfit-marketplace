# VeganFit para tu asistente de IA (clientes y nutricionistas)

Con esto tu asistente puede usar tu cuenta de VeganFit:

- **Si eres cliente:** tu diario de comidas, tus platos y recetas, tus entrenamientos, medidas y progreso. Por ejemplo:
  «apunta que he desayunado 40 g de avena» o «he repetido pierna con 2,5 kg más en sentadilla».
- **Si eres nutricionista:** tus clientes, sus planes de comidas y rutinas, cobros y progreso. Por ejemplo: «pon a Ana el
  plan de este PDF» o «súbele a Ana una serie en la sentadilla».
- Las cuentas de administración tienen además herramientas propias.

Los cambios delicados (planes, plantillas, pagos registrados, borrados de comidas…) se enseñan en una vista previa y
piden confirmación. Otras cosas, como apuntar una comida o una serie, **se guardan al momento**.

Son dos piezas: la **conexión** con VeganFit (MCP) y tres **guías** (*skills*) que enseñan al asistente a usarla:

| Guía | Para quién | Para qué |
|---|---|---|
| `veganfit-cliente` | Clientes (y un nutricionista para sí mismo) | Diario, platos, recetas y equivalencias, entrenamientos, medidas, progreso, quién ha consultado tus datos |
| `veganfit-nutri` | Nutricionistas | Planes de comidas, catálogo de platos, recetas, diario y progreso de clientes, cobros, altas |
| `veganfit-rutinas` | Nutricionistas | Rutinas, ejercicios y sesiones de entrenamiento |

Para conectar **entras con tu correo y contraseña de VeganFit**: no necesitas ningún token. Qué puede hacer cada cuenta lo
decide el servidor; pregúntale al asistente «¿qué puedo hacer en VeganFit?».

La dirección de VeganFit es **`https://veganfit.es/mcp`**.

**En Claude, la vía recomendada es el plugin `veganfit` desde nuestro *marketplace*** (catálogo)
`clorofilo/veganfit-marketplace`: trae la conexión y las tres guías, y puede actualizarse solo.

| Usas… | Cómo se instala | Cómo se actualiza |
|---|---|---|
| [Claude Code](#claude-code) | Plugin del *marketplace* | Solo, con *Enable auto-update* |
| [Claude Desktop o claude.ai](#claudeai-claude-desktop-y-móvil) (también Cowork) | Plugin del *marketplace* | Solo, con *Sync automatically*; o *Check for updates* |
| [Conector y zips](#alternativa-conector-y-zips) (alternativa, y móvil) | Conector personalizado y tres zips | A mano: volver a subir los zips |
| [Extensión `.mcpb`](docs/token-alternativo.md#claude-desktop-extensión-mcpb) (alternativa con token) | Descargar e instalar | A mano: descargar y reinstalar |
| [opencode](#opencode) | Instalador y `opencode mcp auth` | A mano: repetir el instalador |
| [ChatGPT](docs/chatgpt.md) | Plugin con tu servidor MCP (planes de empresa) | A mano: volver a copiar las guías |

Si tu programa no permite entrar con cuenta, usa un [token personal](docs/token-alternativo.md).

## Si tenías `veganfit-nutri` (cambio incompatible en la 0.5.0)

El plugin ahora se llama **`veganfit`**, porque sirve al nutricionista y al cliente. No cambian los nombres de las guías ni
de los zips. La actualización de `veganfit-nutri` no basta para pasar al nombre nuevo: **quítalo e instala `veganfit`**.

- **Claude Code:**
  ```
  /plugin uninstall veganfit-nutri
  /plugin marketplace update veganfit
  /plugin install veganfit
  ```
- **Claude Desktop y claude.ai:** **Plugins** → `veganfit-nutri` → **Remove**, y después instala `veganfit` (si no aparece,
  pulsa antes **Check for updates**).

Cuenta con volver a entrar con tu cuenta de VeganFit. Si ves alguna guía dos veces, queda una copia antigua: quita el
plugin viejo, los zips subidos a mano o las carpetas copiadas en `~/.claude/skills/`.

En Claude Code el *marketplace* declara además el renombrado (`renames`), que traslada la instalación al refrescar el
catálogo y volver a arrancar. Si ya ves `veganfit` instalado, no hace falta hacer nada más que entrar con tu cuenta. En
Claude Desktop y claude.ai no está documentado ni probado.

## Rutinas de entrenamiento (nutricionistas)

| Para | Herramientas |
|---|---|
| Buscar y consultar | `find_client`, `search_exercises`, `get_client_routine`, `get_client_workout_sessions`, `get_client_progress` |
| Tus plantillas | `list_routine_templates`, `get_routine_template`, `upsert_routine_template`, `edit_routine_template`, `archive_routine_template` |
| La rutina de un cliente | `assign_routines_to_client`, `edit_client_routine`, `refresh_client_routine_from_template`, `unassign_client_routine` |
| Sus entrenamientos | `start_client_workout`, `log_client_set`, `delete_client_set`, `finish_client_workout`, `repeat_client_workout`, `manage_client_exercise_note` |
| Ejercicios propios | `create_exercise` |

Cada cliente tiene **su propia copia**: cambiar una plantilla no cambia las copias. Esta tabla es solo una parte: la lista
completa de tu cuenta la da `what_can_i_do`.

## Cómo entras

Cuando conectas, se abre en el navegador una página de VeganFit:

1. **«Entrar en VeganFit»**: dice qué aplicación pide acceso, y tiene las casillas *Correo* y *Contraseña* y los botones
   *Entrar* y *Cancelar*. Usa tu cuenta de VeganFit, la misma de la web.
2. Después enseña lo que la aplicación podrá hacer según tu cuenta (cliente: ver y modificar tus datos; nutricionista:
   los de tus clientes y los tuyos) y los botones **Permitir** y *Cancelar*.

Escribe la contraseña **solo en esa página**, comprobando que la dirección empieza por `https://veganfit.es/`; nunca en el
chat del asistente. La sesión caduca si pasas 30 días sin usarla y, como mucho, a los 180 días: entonces vuelves a
entrar. Si crees que alguien tiene acceso, avisa al administrador: **cambiar la contraseña no cierra las sesiones ya
abiertas**.

<details>
<summary>Para el administrador: cuentas, cierre de sesiones y mensaje para enviar</summary>

La cuenta debe existir en VeganFit y, si es de cliente o nutricionista, estar activa. Para cerrar las sesiones de alguien (baja,
o sospecha de robo de contraseña o de equipo), desde `webapp/` en el servidor:

```bash
venv/bin/python -m mcp_server.manage_tokens sessions --email persona@ejemplo.com
venv/bin/python -m mcp_server.manage_tokens revoke-sessions --email persona@ejemplo.com
```

Desactivar la cuenta o cambiar la contraseña no basta: hay que revocar las sesiones.

Mensaje propuesto:

> Hola, ya puedes usar VeganFit desde tu asistente de IA. No necesitas ningún código: entras con tu correo y contraseña
> de VeganFit. Sigue los pasos de tu aplicación aquí: https://github.com/clorofilo/veganfit-marketplace
> Cuando termines, pregúntale al asistente «¿qué puedo hacer en VeganFit?».

</details>

## Claude Code

**1. Escribe esto dentro de Claude Code:**

```
/plugin marketplace add clorofilo/veganfit-marketplace
/plugin install veganfit
```

Elige *Install for you*. En Claude Code 2.1.275 o posterior vale también en una línea:
`/plugin install veganfit --marketplace clorofilo/veganfit-marketplace`.

**2. Entra con tu cuenta.** Escribe `/mcp`, elige `plugin:veganfit:veganfit` (aparece como *needs sign-in*) y
pulsa **Authenticate**. Entra en la página de VeganFit que se abre y pulsa *Permitir*. Si no aparece en `/mcp`, cierra y
vuelve a abrir Claude Code.

En un servidor sin navegador (por SSH), desde la terminal: `claude mcp login plugin:veganfit:veganfit --no-browser`.

**3. Activa las actualizaciones automáticas (una sola vez).** Escribe `/plugin`, abre la pestaña **Marketplaces**, elige
`veganfit` y pulsa **Enable auto-update**. Desde entonces, al arrancar cada sesión Claude Code refresca el catálogo e
instala la versión nueva. Si te pide recargar, ejecuta `/reload-plugins`.

Sin la actualización automática, a mano: `/plugin marketplace update veganfit` y
`/plugin update veganfit@veganfit`. **Si venías de la 0.1.x con token**, después de actualizar haz el paso 2: el
token ya no se usa.

**Salir:** `/mcp` → VeganFit → *Clear authentication*.

## claude.ai, Claude Desktop y móvil

**Vía recomendada: el plugin.** Incluye el conector `https://veganfit.es/mcp` y las tres guías, y sirve en Claude Desktop
y en claude.ai (también en Cowork). Los nombres van en inglés; en tu pantalla pueden aparecer traducidos. **No se ha
probado con la aplicación real.**

1. Abre **Plugins** → **Add** → **Add marketplace**.
2. Escribe `clorofilo/veganfit-marketplace` (o `https://github.com/clorofilo/veganfit-marketplace`).
3. Instala **veganfit**.
4. Conecta VeganFit cuando te lo pida y entra en la página que se abre ([Cómo entras](#cómo-entras)).

**Para actualizar:** activa **Sync automatically** (disponible para repositorios públicos de github.com, como este): las
versiones nuevas se aplican en tu cuenta sin que tengas que aceptar nada. Si no lo activas, pulsa **Check for updates**
de vez en cuando.

Si antes habías añadido el conector a mano o subido los zips, quítalos para no tener VeganFit ni las guías dos veces.

### Alternativa: conector y zips

Úsala si no puedes añadir el *marketplace*, o en el móvil. El conector se añade a **tu cuenta de Claude**, así que sirve
en la web y en las aplicaciones. **Las guías subidas como zip no se actualizan solas.**

> Los pasos salen de la
> [ayuda de Anthropic](https://support.claude.com/en/articles/11175166-getting-started-with-custom-connectors-using-remote-mcp),
> consultada el 28-12-2026. La ayuda da los nombres en inglés; en tu pantalla pueden aparecer traducidos. De la aplicación
> real solo está probada la conexión desde Claude Desktop con el cliente OAuth de Claude (CIMD).

**1. La conexión** (en claude.ai desde el navegador, o en Claude Desktop):

1. Abre *Ajustes → Conectores* (<https://claude.ai/customize/connectors>).
2. Pulsa **+ Add** (*Añadir*) → **Add custom connector** (*Añadir conector personalizado*).
3. Escribe la dirección `https://veganfit.es/mcp` (y, en *Nombre*, `veganfit`) y pulsa **Continue** si lo pide.
4. En *Método de inicio de sesión* (*Sign-in method*) deja **OAuth**, que se detecta solo. En el desplegable *Cliente OAuth*
   deja **Cliente OAuth de Claude (CIMD)** (en inglés, *Claude OAuth client (CIMD)*), que viene por defecto y es el
   recomendado, y pulsa **Add**.
   - **Registro automático (DCR)** también funciona, porque el servidor expone `/oauth/register`.
   - **Tu propio cliente OAuth** no es necesario.
5. Pulsa **Connect** (*Conectar*) y entra en la página de VeganFit ([Cómo entras](#cómo-entras)).

En una conversación: botón **+** (abajo a la izquierda) → **Connectors** → activa VeganFit.

- **Planes:** Free (un solo conector personalizado), Pro, Max, Team y Enterprise.
- **Team y Enterprise:** primero lo añade un propietario de la organización en
  <https://claude.ai/admin-settings/connectors> (*Add → Custom → Web*); después cada persona pulsa *Connect* y entra
  con su propia cuenta.
- **Móvil:** añádelo desde la web; según la ayuda, los conectores remotos funcionan también en las aplicaciones móviles.
  Añadirlo desde el propio móvil no está documentado.

**2. Las guías.** Si eres cliente, descarga
**[veganfit-cliente-skill.zip](https://github.com/clorofilo/veganfit-marketplace/releases/latest/download/veganfit-cliente-skill.zip)**.
Si eres nutricionista, descarga **[veganfit-nutri-skill.zip](https://github.com/clorofilo/veganfit-marketplace/releases/latest/download/veganfit-nutri-skill.zip)**
y **[veganfit-rutinas-skill.zip](https://github.com/clorofilo/veganfit-marketplace/releases/latest/download/veganfit-rutinas-skill.zip)**
(y el de cliente si también llevas ahí tu propio diario). Súbelos sin descomprimir, uno a uno, en *Personalizar → Skills → + → Subir skill* (según la versión: *Plugins → Añadir*).
Necesitas tener activada la ejecución de código (*Ajustes → Capacidades*); en cuentas de equipo la activa el
administrador.

**Para actualizar las guías:** cuando haya una versión nueva, descarga los zips otra vez y vuelve a subirlos en el mismo
sitio. El conector no hay que tocarlo.

**Alternativa solo para Claude Desktop, con token:** la [extensión `.mcpb`](docs/token-alternativo.md#claude-desktop-extensión-mcpb).
No actives a la vez la extensión y el conector o el plugin: tendrías VeganFit dos veces. La extensión no se actualiza
sola: para actualizarla, descarga el `.mcpb` nuevo y reinstálalo.

## opencode

Una línea, en una terminal. Deja instaladas la conexión y las tres guías.

Mac y Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/clorofilo/veganfit-marketplace/main/install-opencode.sh | bash
```

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/clorofilo/veganfit-marketplace/main/install-opencode.ps1 | iex
```

Después entra con tu cuenta (se abre el navegador) y abre opencode:

```bash
opencode mcp auth veganfit
```

Para actualizar, repite la línea del instalador. Para salir: `opencode mcp logout veganfit`.

No se actualiza solo. A mano: copia [`opencode/opencode.json`](opencode/opencode.json) en tu configuración y las carpetas
[`veganfit-cliente`](plugins/veganfit/skills/veganfit-cliente),
[`veganfit-nutri`](plugins/veganfit/skills/veganfit-nutri) y
[`veganfit-rutinas`](plugins/veganfit/skills/veganfit-rutinas) en `~/.config/opencode/skills/`.

## Comprueba que funciona

Pídele a tu asistente:

> ¿qué puedo hacer en VeganFit?

Debe responder según tu cuenta. Si eres cliente, prueba «¿qué he comido hoy?»; si eres nutricionista, «lista mis
clientes», y haz la **primera carga de un plan con un cliente de prueba**.

## Si algo falla

| Lo que ves | Qué hacer |
|---|---|
| *needs sign-in*, *Needs authentication* o `401` | Falta entrar o la sesión ha caducado: repite el paso de entrar de tu aplicación. |
| La página no acepta tu contraseña | Prueba en la web de VeganFit; si tampoco entra, recupérala allí. Tras varios intentos seguidos, espera 15 minutos. |
| Has pulsado *Permitir* y no vuelve a la aplicación | Cierra esa página, repite la conexión y, si sigue igual, avisa al administrador con el nombre del navegador. |
| `403` o una página de Cloudflare | La protección de la web ha bloqueado la conexión. Prueba sin VPN y avisa al administrador. |
| `429`, «demasiadas peticiones» | Espera un minuto. |
| `503` o no conecta | VeganFit no está disponible. Inténtalo en unos minutos. |
| El asistente no encuentra a un cliente | Comprueba en la web que esté vinculado a ti. |
| El asistente dice que no tiene herramientas para cargar planes o rutinas | Cierra y vuelve a abrir la aplicación. Si sigue igual, avisa al administrador. |

## Privacidad y RGPD

- Lo que el asistente lee y escribe en VeganFit (nombres y correos, platos, medidas, historial) y los
  documentos que le adjuntes **pasan por el proveedor del asistente que uses** (Anthropic, OpenAI o el modelo que tengas
  configurado en opencode). Son datos personales y algunos pueden ser de salud: antes de usarlo, asegúrate de tener base
  legal, de haber informado a tus clientes y de que las condiciones de tu cuenta del asistente lo permitan (revisa si usa
  tus conversaciones para entrenar). Si eres cliente, son **tus** datos los que pasan por ese proveedor.
- Comparte solo lo necesario. Puedes quitar del PDF nombres y datos que no hagan falta para el plan.
- El servidor de VeganFit **no recibe ni guarda los documentos adjuntos**: el asistente los lee y envía únicamente los
  datos del plan o de la rutina.
- La aplicación guarda la sesión, no tu contraseña. No uses un ordenador compartido. Si usas
  [token](docs/token-alternativo.md), ahí se explica dónde queda.

## Para quien mantiene este repositorio

- Los skills se escriben en el repositorio del servidor. Para traer una versión nueva: `scripts/sync-skill.sh RUTA` (una vez
  por skill) y commit.
- La extensión se construye con `scripts/build-mcpb.sh`; tras cambiar `desktop/` sube la versión en
  `desktop/manifest.json` y publica una *release* con `dist/veganfit.mcpb`, `dist/veganfit-nutri-skill.zip`,
  `dist/veganfit-rutinas-skill.zip`, `dist/veganfit-cliente-skill.zip` y sus `SHA256SUMS`. Si cambia un skill, también hay *release* nueva.
- El plugin no lleva `version` (ni `plugin.json` ni la entrada del *marketplace*): así cada *push* a `main` cuenta como
  versión nueva. Ver [docs/ESTADO.md](docs/ESTADO.md#mantenimiento).
- Pruebas: `node --test tests/proxy.test.mjs`, `tests/install.test.sh bash` (o `pwsh`), `python3 scripts/pack.py check` y `claude plugin validate .`.
- Qué está probado y qué no: [docs/ESTADO.md](docs/ESTADO.md).

El servidor no está en este repositorio. Licencia: [LICENSE](LICENSE).
