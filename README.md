# VeganFit para tu asistente de IA (nutricionistas)

Con esto tu asistente puede trabajar con tus clientes de VeganFit. Por ejemplo: «pon a Ana el plan de este PDF».
Antes de guardar nada te enseña una vista previa y te pide que confirmes.

Son dos piezas: la **conexión** con VeganFit (MCP) y la **guía** que enseña al asistente a cargar planes (el *skill*
`veganfit-nutri`).

| Usas… | Qué hay hoy |
|---|---|
| [Claude Code](#claude-code) | Conexión y guía en una sola orden |
| [Claude Desktop](#claude-desktop) | Extensión (conexión) y un zip (guía) |
| [opencode](#opencode) | Conexión y guía en una sola orden |
| [claude.ai en el navegador](#claudeai-en-el-navegador) | Solo la guía: **no se puede conectar** |
| [ChatGPT](docs/chatgpt.md) | **Todavía no se puede conectar** |

## Cómo conseguir tu token

El token es tu contraseña personal para que el asistente entre en VeganFit en tu nombre. **No puedes generarlo tú**: lo
crea el administrador de VeganFit y te lo envía. Pídeselo. Empieza por `vfmcp_` y normalmente caduca en un año.

- No lo pegues **en el chat del asistente**, ni lo compartas. Solo en las casillas o preguntas que se indican abajo.
- Si crees que alguien lo ha visto, avisa: se anula en el momento y te envían otro.

<details>
<summary>Para el administrador: cómo crear el token y mensaje para enviarlo</summary>

La cuenta debe existir en VeganFit, estar activa y tener rol de nutricionista. Desde `webapp/`, en el servidor:

```bash
venv/bin/python -m mcp_server.manage_tokens create --email nutri@ejemplo.com --out ~/veganfit-token-nombre.txt \
  --label "Nombre - asistente IA" --days 365
```

El token queda en ese fichero (no se muestra por pantalla). Envíalo por un canal privado, borra el fichero y, si hace
falta anularlo, usa `manage_tokens list` y `manage_tokens revoke <id>`.

Mensaje propuesto:

> Hola, ya puedes usar VeganFit desde tu asistente de IA. Tu token personal es el que te paso aparte (empieza por
> `vfmcp_`). Es como una contraseña: no lo reenvíes ni lo pegues en el chat.
> Sigue los pasos de tu aplicación aquí: https://github.com/clorofilo/veganfit-marketplace
> Cuando termines, pídele al asistente «lista mis clientes». Caduca el ___; avísame antes y te doy otro.

</details>

## Claude Code

**1. Escribe esto dentro de Claude Code:**

```
/plugin install veganfit-nutri --marketplace clorofilo/veganfit-marketplace
```

**2. Responde a lo que pregunte:** pulsa `y` para añadir el catálogo, elige *Install for you* y, en la casilla
**Token de VeganFit**, pega tu token y guarda (*Save*). No hay que tocar variables ni ficheros.

Si tu versión es antigua y no admite la orden del paso 1, son dos:

```
/plugin marketplace add clorofilo/veganfit-marketplace
/plugin install veganfit-nutri@veganfit
```

**Poner o cambiar el token** (también si cerraste la casilla sin rellenarla):

```
/plugin configure veganfit-nutri@veganfit
```

**Actualizar:** `/plugin marketplace update veganfit` y `/plugin update veganfit-nutri@veganfit`. Si tenías la versión
0.1.0, con la variable `VEGANFIT_TOKEN`, pon después el token con la orden de arriba; la variable ya no se usa.

## Claude Desktop

**1. La conexión.** Descarga **[veganfit.mcpb](https://github.com/clorofilo/veganfit-marketplace/releases/latest/download/veganfit.mcpb)**
y ábrelo con doble clic (o arrástralo a *Ajustes → Extensiones*). Pulsa *Instalar*, pega tu token en la casilla
**Token de VeganFit** y activa la extensión. No hace falta instalar Python ni nada más.

**2. La guía.** Descarga **[veganfit-nutri-skill.zip](https://github.com/clorofilo/veganfit-marketplace/releases/latest/download/veganfit-nutri-skill.zip)**
(sin descomprimirlo) y súbelo en *Personalizar → Skills → + → Subir skill* (según la versión: *Plugins → Añadir*).
Necesitas tener activada la ejecución de código (*Ajustes → Capacidades*); en cuentas de equipo la activa el
administrador.

## opencode

Una línea, en una terminal. Te pide el token (no se ve al escribirlo) y deja instaladas la conexión y la guía.

Mac y Linux:

```bash
curl -fsSL https://raw.githubusercontent.com/clorofilo/veganfit-marketplace/main/install-opencode.sh | bash
```

Windows (PowerShell):

```powershell
irm https://raw.githubusercontent.com/clorofilo/veganfit-marketplace/main/install-opencode.ps1 | iex
```

Cierra y vuelve a abrir opencode. Para actualizar o cambiar el token, repite la misma línea.

El token se guarda en `~/.config/opencode/veganfit-token`. Si prefieres configurarlo a mano con la variable
`VEGANFIT_TOKEN`, usa el fragmento de [`opencode/opencode.json`](opencode/opencode.json) y copia la carpeta
[`veganfit-nutri`](plugins/veganfit-nutri/skills/veganfit-nutri) a `~/.config/opencode/skills/`.

## claude.ai en el navegador

Puedes subir el zip de la guía, pero no la conexión: la extensión `.mcpb` es solo para Claude Desktop, y esta guía no
incluye un conector web. Para trabajar con tus clientes usa una de las otras aplicaciones.

## Comprueba que funciona

Pídele a tu asistente:

> lista mis clientes

Deben salir los tuyos. Después, haz la **primera carga de un plan con un cliente de prueba**.

## Si algo falla

| Lo que ves | Qué hacer |
|---|---|
| `401`, «token no válido, caducado o revocado» | Revisa que esté completo (empieza por `vfmcp_`, sin espacios). Si lo está, habrá caducado o se habrá anulado: pide otro. |
| Claude Code: no aparece VeganFit recién instalado | Falta el token: `/plugin configure veganfit-nutri@veganfit`. |
| Cambiar el token | Claude Code: `/plugin configure veganfit-nutri@veganfit`. Claude Desktop: *Ajustes → Extensiones → VeganFit*. opencode: repite la línea de instalación. |
| `403` o una página de Cloudflare | La protección de la web ha bloqueado la conexión. Ocurre con programas propios cuyo *User-Agent* es el de Python; las instalaciones de esta guía no lo usan. Prueba sin VPN y avisa al administrador. |
| `429`, «demasiadas peticiones» | Espera un minuto. |
| `503` o no conecta | VeganFit no está disponible. Inténtalo en unos minutos. |
| El asistente no encuentra a un cliente | Comprueba en la web que esté vinculado a ti. |
| El asistente dice que no tiene herramientas para cargar planes | Cierra y vuelve a abrir la aplicación. Si sigue igual, avisa al administrador. |

## Privacidad y RGPD

- Lo que el asistente lee y escribe en VeganFit (nombres y correos de clientes, platos, medidas, historial) y los
  documentos que le adjuntes **pasan por el proveedor del asistente que uses** (Anthropic, OpenAI o el modelo que tengas
  configurado en opencode). Son datos personales y algunos pueden ser de salud: antes de usarlo, asegúrate de tener base
  legal, de haber informado a tus clientes y de que las condiciones de tu cuenta del asistente lo permitan (revisa si usa
  tus conversaciones para entrenar).
- Comparte solo lo necesario. Puedes quitar del PDF nombres y datos que no hagan falta para el plan.
- El servidor de VeganFit **no recibe ni guarda los documentos adjuntos**: el asistente los lee y envía únicamente los
  datos del plan.
- Dónde queda tu token: Claude Desktop y Claude Code lo tratan como dato sensible (Claude Code usa el llavero en Mac y,
  donde no lo hay, un fichero privado de tu usuario). opencode lo guarda en texto en un fichero de tu usuario. No uses un
  ordenador compartido.

## Para quien mantiene este repositorio

- El skill se escribe en el repositorio del servidor. Para traer una versión nueva: `scripts/sync-skill.sh RUTA` y commit.
- La extensión se construye con `scripts/build-mcpb.sh`; tras cambiar `desktop/` sube la versión en
  `desktop/manifest.json` y publica una *release* con `dist/veganfit.mcpb` y `dist/veganfit-nutri-skill.zip`.
- Pruebas: `node --test tests/proxy.test.mjs`, `python3 scripts/pack.py check` y `claude plugin validate .`.
- Qué está probado y qué no: [docs/ESTADO.md](docs/ESTADO.md).

El servidor no está en este repositorio. Licencia: [LICENSE](LICENSE).
