# Conectar con un token personal (alternativa)

Lo recomendado en Claude es el [plugin del *marketplace*](../README.md) y
[entrar con tu cuenta de VeganFit](../README.md#cómo-entras), que se actualiza solo. Usa un token solo si tu programa no permite
entrar así, o no tiene navegador (scripts, servidores).

## Cómo conseguirlo

El token es una contraseña personal para que el asistente entre en VeganFit en tu nombre. **No puedes generarlo tú**: lo
crea el administrador y te lo envía. Empieza por `vfmcp_` y normalmente caduca en un año.

- No lo pegues en el chat del asistente, ni lo compartas, ni lo pongas en la dirección del servidor.
- Si crees que alguien lo ha visto, avisa: se anula en el momento y te envían otro.

<details>
<summary>Para el administrador: cómo crearlo y anularlo</summary>

La cuenta debe existir en VeganFit y, si es de cliente o nutricionista, estar activa. Desde `webapp/`, en el servidor:

```bash
venv/bin/python -m mcp_server.manage_tokens create --email persona@ejemplo.com --out ~/veganfit-token-nombre.txt \
  --label "Nombre - asistente IA" --days 365
```

El token queda en ese fichero (no se muestra por pantalla). Envíalo por un canal privado y borra el fichero. Para
anularlo: `manage_tokens list` y `manage_tokens revoke <id>`.

</details>

El servidor es `https://veganfit.es/mcp` y el token va en la cabecera `Authorization: Bearer <token>`.

## Claude Code

No instales el plugin a la vez que esta conexión, o tendrás VeganFit dos veces. Guarda el token en la variable de entorno
`VEGANFIT_TOKEN` y ejecuta, **con comillas simples** para que se guarde el nombre de la variable y no el token:

```bash
claude mcp add --transport http --scope user veganfit https://veganfit.es/mcp \
  --header 'Authorization: Bearer ${VEGANFIT_TOKEN}'
```

Las guías: copia las carpetas [`veganfit-cliente`](../plugins/veganfit-nutri/skills/veganfit-cliente),
[`veganfit-nutri`](../plugins/veganfit-nutri/skills/veganfit-nutri) y
[`veganfit-rutinas`](../plugins/veganfit-nutri/skills/veganfit-rutinas) en `~/.claude/skills/`.
No se actualizan solas: cuando haya una versión nueva, vuelve a copiarlas.

## Claude Desktop: extensión `.mcpb`

1. Descarga **[veganfit.mcpb](https://github.com/clorofilo/veganfit-marketplace/releases/latest/download/veganfit.mcpb)**
   y ábrelo con doble clic (o arrástralo a *Ajustes → Extensiones*).
2. Pulsa *Instalar*, pega tu token en la casilla **Token de VeganFit** y activa la extensión. No hace falta instalar
   Python ni nada más.
3. Sube las guías como se explica en el [README](../README.md#alternativa-conector-y-zips).

No se actualiza sola: para actualizar, descarga el `.mcpb` nuevo y reinstálalo, y vuelve a subir los zips.

No se ha probado con la aplicación real. Claude Desktop guarda el token como dato sensible.

## opencode

El mismo instalador, en modo token. Lo pide sin mostrarlo y lo guarda en `~/.config/opencode/veganfit-token`, en texto,
con permisos solo para tu usuario.
Para actualizar, repite la orden.

```bash
curl -fsSL https://raw.githubusercontent.com/clorofilo/veganfit-marketplace/main/install-opencode.sh | VEGANFIT_MODE=token bash
```

```powershell
$env:VEGANFIT_MODE = 'token'; irm https://raw.githubusercontent.com/clorofilo/veganfit-marketplace/main/install-opencode.ps1 | iex
```

A mano, con la variable de entorno:

```json
"veganfit": {
  "type": "remote",
  "url": "https://veganfit.es/mcp",
  "oauth": false,
  "headers": { "Authorization": "Bearer {env:VEGANFIT_TOKEN}" }
}
```

Para volver a entrar con tu cuenta, repite el instalador sin `VEGANFIT_MODE` (en PowerShell:
`Remove-Item Env:VEGANFIT_MODE`).
