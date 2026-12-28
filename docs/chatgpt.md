# VeganFit en ChatGPT

**Hoy no se puede conectar ChatGPT con VeganFit.** No es un fallo de tu configuración.

## Por qué

VeganFit identifica a cada nutricionista con un token enviado en una cabecera. La documentación de OpenAI consultada el
28-12-2026 solo ofrece, para servidores MCP propios, **OAuth**, **sin autenticación** u «OAuth o sin autenticación»; no
ofrece pegar un token o una cabecera. VeganFit todavía no tiene OAuth.

No pongas el token en la dirección del servidor ni en el chat, y no uses intermediarios de terceros para saltarte esto:
les entregarías el acceso a los datos de tus clientes.

## Cuando VeganFit tenga OAuth

Según la misma documentación:

- El conector MCP propio está disponible en ChatGPT **Business, Enterprise y Edu**, en la web (no en el móvil). Los planes
  personales (Free, Plus, Pro) no figuran.
- En Business solo pueden crearlo los administradores de la cuenta. En Enterprise/Edu el administrador puede permitirlo
  a otros miembros.
- Se añade en *Plugins → + → Add custom MCP server*, con la dirección `https://veganfit.es/mcp/` y autenticación OAuth.
  Ya no hace falta activar el modo desarrollador.

Esto está sin probar: no es una promesa de que vaya a funcionar.

## La guía (skill)

ChatGPT Business y Enterprise/Edu tienen *skills*, pero no hemos probado a subir el nuestro, y **sin conexión no puede
leer ni guardar nada en VeganFit**. Cuando haya conexión, si no puedes usar el skill, crea un proyecto y pega en sus
instrucciones el texto de [SKILL.md](../plugins/veganfit-nutri/skills/veganfit-nutri/SKILL.md) desde «Reglas que no se
saltan» hasta el final de «Cuándo preguntar».

Con ese texto y sin conexión, ChatGPT puede como mucho ayudarte a ordenar un plan que luego metas tú en la web. Recuerda
que los datos de tus clientes pasan igualmente por OpenAI.
