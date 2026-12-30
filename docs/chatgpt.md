# VeganFit en ChatGPT

VeganFit ya permite entrar con tu cuenta (OAuth), que es lo que ChatGPT necesita. **No se ha probado desde ChatGPT**: los
pasos salen de la documentación de OpenAI consultada el 28-12-2026.

## Qué plan hace falta

- La ayuda de OpenAI ofrece los servidores MCP propios en **ChatGPT Business, Enterprise y Edu**, **en la web** (no en el
  móvil). Free, Go, Plus y Pro no aparecen; no hemos comprobado si tienen la opción.
- En **Business** solo administradores y propietarios pueden crear y publicar el plugin. En Enterprise/Edu el
  administrador puede dejar que otros miembros creen conexiones, pero solo administradores y propietarios lo publican.
- ChatGPT admite herramientas de lectura y de escritura; las de escritura piden confirmación por defecto y, en un espacio
  de trabajo, puede que el administrador tenga que activarlas.

## Pasos

No hace falta activar el modo desarrollador. Los nombres están en inglés, como en la documentación.

1. En la web, abre <https://chatgpt.com/plugins>.
2. Pulsa **+** → **Add custom MCP server**.
3. Ponle nombre (por ejemplo, *VeganFit*).
4. En **Connection**, escribe la **Server URL**: `https://veganfit.es/mcp`
5. En autenticación elige **OAuth**. No hay que crear ningún cliente OAuth ni rellenar identificador o secreto: ChatGPT
   se identifica solo. Según la documentación de OpenAI usa CIMD si el servidor lo anuncia (VeganFit lo hace); el
   registro automático (DCR) también está admitido, por si eliges esa opción.
6. Marca **I understand and want to continue** y pulsa **Create as a plugin**.
7. Cuando se abra la página de VeganFit, [entra con tu cuenta](../README.md#cómo-entras) y pulsa *Permitir*.

Cada persona entra con **su propia** cuenta de VeganFit. Si al publicar el plugin se pidiera compartir una sola conexión
para todo el equipo, no lo hagas: los demás verían los clientes de quien entró.

Para comprobarlo, escribe: «¿qué puedo hacer en VeganFit?».

## Las guías (skills)

No hemos probado a subir nuestros *skills* a ChatGPT. Si no puedes, crea un proyecto y pega en sus instrucciones el texto
que te corresponda, desde «Reglas que no se saltan»:

- **Cliente:** [veganfit-cliente](../plugins/veganfit/skills/veganfit-cliente/SKILL.md), hasta el final de «Cómo hablar».
- **Nutricionista:** [veganfit-nutri](../plugins/veganfit/skills/veganfit-nutri/SKILL.md), hasta antes de «Conectar»;
  para entrenamientos añade [veganfit-rutinas](../plugins/veganfit/skills/veganfit-rutinas/SKILL.md), hasta el final
  de «Cómo hablar».

Las guías copiadas a ChatGPT no se actualizan solas: cuando cambien, vuelve a subirlas o a pegar el texto.

Recuerda que tus datos, o los de tus clientes, pasan por OpenAI.

## Fuentes

- <https://help.openai.com/en/articles/12584461-developer-mode-apps-and-full-mcp-connectors-in-chatgpt-beta>
- <https://developers.openai.com/api/docs/guides/developer-mode>
- <https://developers.openai.com/apps-sdk/build/auth>
