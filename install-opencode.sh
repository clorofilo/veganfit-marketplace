#!/usr/bin/env bash
# Instala el MCP de VeganFit y los skills veganfit-nutri, veganfit-rutinas y veganfit-cliente en opencode (macOS y Linux).
#   curl -fsSL https://raw.githubusercontent.com/clorofilo/veganfit-marketplace/main/install-opencode.sh | bash
# Por defecto se entra con la cuenta de VeganFit (OAuth). Con VEGANFIT_MODE=token usa un token personal.
set -euo pipefail

# Todo dentro de main: si la descarga se corta a medias, no se ejecuta nada
main() {
  local base=${VEGANFIT_RAW_BASE:-https://raw.githubusercontent.com/clorofilo/veganfit-marketplace/main}
  local url=https://veganfit.es/mcp
  local dir=${XDG_CONFIG_HOME:-$HOME/.config}/opencode
  local mode=${VEGANFIT_MODE:-oauth} token='' entry skill

  command -v curl >/dev/null || { echo "Hace falta curl." >&2; return 1; }
  case $mode in
    oauth) entry="{\"type\":\"remote\",\"url\":\"$url\"}" ;;
    token)
      token=${VEGANFIT_TOKEN:-}
      if [ -z "$token" ]; then
        # Se lee del teclado, no de la tubería: no se ve ni queda en el historial
        { printf 'Pega tu token de VeganFit (no se verá) y pulsa Intro: ' >/dev/tty; IFS= read -rs token </dev/tty; echo >/dev/tty; } ||
          { echo "No puedo pedir el token: ejecuta esto en una terminal." >&2; return 1; }
      fi
      token=$(printf '%s' "$token" | tr -d '[:space:]')
      [[ $token =~ ^vfmcp_[A-Za-z0-9_-]{43}$ ]] || { echo "Eso no parece un token de VeganFit (empieza por vfmcp_)." >&2; return 1; }
      entry="{\"type\":\"remote\",\"url\":\"$url\",\"oauth\":false,\"headers\":{\"Authorization\":\"Bearer {file:./veganfit-token}\"}}"
      ;;
    *) echo "VEGANFIT_MODE solo puede ser oauth o token." >&2; return 1 ;;
  esac

  umask 077
  mkdir -p "$dir"
  if [ "$mode" = token ]; then
    printf '%s' "$token" >"$dir/veganfit-token"
    chmod 600 "$dir/veganfit-token"
  fi
  for skill in veganfit-nutri veganfit-rutinas veganfit-cliente; do
    mkdir -p "$dir/skills/$skill"
    curl -fsSL "$base/plugins/veganfit-nutri/skills/$skill/SKILL.md" -o "$dir/skills/$skill/SKILL.md.tmp"
    mv "$dir/skills/$skill/SKILL.md.tmp" "$dir/skills/$skill/SKILL.md"
    echo "Skill instalado en $dir/skills/$skill"
  done

  write_config "$dir" "$entry" || {
    echo "No he podido editar tu configuración sin riesgo. Añade esto a mano dentro de \"mcp\" en $dir/opencode.json:" >&2
    printf '"veganfit": %s\n' "$entry" >&2
    return 1
  }
  echo "Conexión añadida a $dir/opencode.json"

  if [ "$mode" = oauth ]; then
    [ ! -f "$dir/veganfit-token" ] || echo "Ya no se usa el token guardado en $dir/veganfit-token: puedes borrarlo."
    echo "Falta un paso. Entra con tu cuenta de VeganFit ejecutando:  opencode mcp auth veganfit"
    return 0
  fi

  # El token va por la entrada estándar de curl para que no aparezca en la lista de procesos
  local status
  status=$(printf 'header = "Authorization: Bearer %s"\n' "$token" |
    curl -s -o /dev/null -w '%{http_code}' -m 20 -K - -X POST "${VEGANFIT_CHECK_URL:-$url}" \
      -H 'Content-Type: application/json' -H 'Accept: application/json, text/event-stream' \
      -d '{"jsonrpc":"2.0","id":1,"method":"ping"}') || status=000
  case $status in
    200) echo "Token comprobado. Abre opencode y pregunta: ¿qué puedo hacer en VeganFit?" ;;
    401) echo "Instalado, pero VeganFit rechaza el token (caducado, revocado o mal copiado). Pide otro y repite." >&2; return 1 ;;
    *) echo "Instalado, pero no he podido comprobar el token (respuesta $status). Prueba en opencode: ¿qué puedo hacer en VeganFit?" ;;
  esac
}

# Añade mcp.veganfit sin tocar el resto. Usa lo que haya: jq, python3 o node.
write_config() {
  local file=$1/opencode.json entry=$2 tmp
  if [ ! -s "$file" ]; then
    # shellcheck disable=SC2016  # "$schema" va literal
    printf '{\n  "$schema": "https://opencode.ai/config.json",\n  "mcp": { "veganfit": %s }\n}\n' "$entry" >"$file"
    return
  fi
  tmp=$file.tmp
  if command -v jq >/dev/null; then
    jq --argjson e "$entry" 'if (.mcp.servers? | type) == "object" then .mcp.servers.veganfit = $e else .mcp.veganfit = $e end' "$file" >"$tmp" 2>/dev/null
  elif command -v python3 >/dev/null; then
    python3 -I -c '
import json, sys
config = json.load(open(sys.argv[1], encoding="utf-8"))
mcp = config.setdefault("mcp", {})
(mcp["servers"] if isinstance(mcp.get("servers"), dict) else mcp)["veganfit"] = json.loads(sys.argv[2])
print(json.dumps(config, indent=2, ensure_ascii=False))' "$file" "$entry" >"$tmp" 2>/dev/null
  elif command -v node >/dev/null; then
    node -e '
const c = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"));
c.mcp ??= {};
(c.mcp.servers && typeof c.mcp.servers === "object" ? c.mcp.servers : c.mcp).veganfit = JSON.parse(process.argv[2]);
console.log(JSON.stringify(c, null, 2));' "$file" "$entry" >"$tmp" 2>/dev/null
  else
    return 1
  fi || { rm -f "$tmp"; return 1; }
  cp "$file" "$file.bak"
  mv "$tmp" "$file"
}

main "$@"
