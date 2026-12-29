# veganfit-nutri

Plugin de VeganFit para nutricionistas: conecta Claude Code con el servidor MCP de VeganFit (`https://veganfit.es/mcp`)
y añade dos skills:

- `veganfit-nutri`: cargar el plan de comidas de un cliente desde un PDF, un Excel o una captura.
- `veganfit-rutinas`: crear, asignar y ajustar rutinas de entrenamiento, también desde un documento.

En ambos, con vista previa y confirmación antes de guardar.

## Herramientas de rutinas

- Consultar: `find_client`, `search_exercises`, `get_client_routine`, `get_client_workout_sessions`,
  `list_routine_templates`, `get_routine_template`.
- Plantillas: `upsert_routine_template`, `edit_routine_template`, `archive_routine_template`, `create_exercise`.
- Clientes: `assign_routines_to_client`, `edit_client_routine`, `refresh_client_routine_from_template`,
  `unassign_client_routine`.

Después de instalarlo, `/mcp` → `plugin:veganfit-nutri:veganfit` → **Authenticate** y entra con tu cuenta de VeganFit (OAuth).
No hace falta ningún token.
Instrucciones y privacidad (Privacy):
<https://github.com/clorofilo/veganfit-marketplace#privacidad-y-rgpd>

## Instalación

```
/plugin install veganfit-nutri --marketplace clorofilo/veganfit-marketplace
```
