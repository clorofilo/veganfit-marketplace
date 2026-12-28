# veganfit-nutri

Plugin de VeganFit para nutricionistas: conecta Claude Code con el servidor MCP de VeganFit (`https://veganfit.es/mcp`)
y añade el skill `veganfit-nutri`, que guía al agente para cargar el plan de comidas de un cliente desde un PDF, un Excel o
una captura, con vista previa y confirmación antes de guardar.

Después de instalarlo, `/mcp` → `plugin:veganfit-nutri:veganfit` → **Authenticate** y entra con tu cuenta de VeganFit (OAuth).
No hace falta ningún token.
Instrucciones y privacidad (Privacy):
<https://github.com/clorofilo/veganfit-marketplace#privacidad-y-rgpd>

## Instalación

```
/plugin install veganfit-nutri --marketplace clorofilo/veganfit-marketplace
```
