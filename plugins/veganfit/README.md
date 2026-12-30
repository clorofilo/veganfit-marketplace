# veganfit

Plugin de VeganFit para clientes y nutricionistas: conecta Claude (Code, Desktop y
claude.ai) con el servidor MCP de VeganFit (`https://veganfit.es/mcp`) y añade tres skills:

- `veganfit-cliente`: tu diario, platos, recetas, entrenamientos, medidas y progreso.
- `veganfit-nutri`: la consulta de nutrición: planes de comidas (también desde un PDF, Excel o captura), catálogo,
  diario y progreso de clientes, cobros y altas.
- `veganfit-rutinas`: rutinas y sesiones de entrenamiento de tus clientes.

Los cambios delicados llevan vista previa y confirmación; otros, como apuntar comidas o series, se guardan al momento.
Lo que puede hacer tu cuenta lo dice la herramienta `what_can_i_do`.

**¿Tenías `veganfit-nutri`?** El plugin se ha renombrado:
[quítalo e instala `veganfit`](https://github.com/clorofilo/veganfit-marketplace#readme).

## Instalación y actualización

Es la vía recomendada: se instala desde el *marketplace* y puede actualizarse solo.

### Claude Code

```
/plugin marketplace add clorofilo/veganfit-marketplace
/plugin install veganfit
```

En Claude Code 2.1.275 o posterior vale también en una línea:
`/plugin install veganfit --marketplace clorofilo/veganfit-marketplace`.

Después, `/mcp` → `plugin:veganfit:veganfit` → **Authenticate** y entra con tu cuenta de VeganFit (OAuth). No hace
falta ningún token.

Para que se actualice solo: `/plugin` → pestaña **Marketplaces** → `veganfit` → **Enable auto-update**.

### Claude Desktop y claude.ai (Cowork)

**Plugins** → **Add** → **Add marketplace** → `clorofilo/veganfit-marketplace` → instala **veganfit** y entra con tu
cuenta de VeganFit. Para actualizar, activa **Sync automatically** o pulsa **Check for updates**.

### Otras vías

El zip de cada skill, el instalador de opencode y la extensión `.mcpb` no se actualizan solos. Ver las
[instrucciones completas](https://github.com/clorofilo/veganfit-marketplace#readme).

Privacidad (Privacy): <https://github.com/clorofilo/veganfit-marketplace#privacidad-y-rgpd>
