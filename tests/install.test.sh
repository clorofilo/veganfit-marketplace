#!/usr/bin/env bash
# Prueba los instaladores de opencode en un HOME temporal, sin salir a internet: los skills los sirve un HTTP local desde el repo.
#   tests/install.test.sh bash|pwsh
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
shell=${1:-bash}
tmp=$(mktemp -d)
port=$((20000 + RANDOM % 20000))
python3 -I -m http.server "$port" --bind 127.0.0.1 --directory "$root" >/dev/null 2>&1 &
server=$!
trap 'kill "$server"; rm -rf "$tmp"' EXIT
base=http://127.0.0.1:$port
curl -fs -o /dev/null --retry 20 --retry-delay 1 --retry-connrefused "$base/LICENSE"
token=vfmcp_$(printf 'Z%.0s' {1..43})

run() { # variables de entorno extra como argumentos
  if [ "$shell" = pwsh ]; then
    env "$@" XDG_CONFIG_HOME="$tmp" VEGANFIT_RAW_BASE="$base" VEGANFIT_CHECK_URL=http://127.0.0.1:9 \
      pwsh -NoProfile -File "$root/install-opencode.ps1"
  else
    env "$@" XDG_CONFIG_HOME="$tmp" VEGANFIT_RAW_BASE="$base" VEGANFIT_CHECK_URL=http://127.0.0.1:9 \
      bash "$root/install-opencode.sh"
  fi
}
check() { jq -e "$1" "$tmp/opencode/opencode.json" >/dev/null || { echo "FALLA: $1" >&2; cat "$tmp/opencode/opencode.json" >&2; exit 1; }; }
oauth='.mcp.veganfit == {"type":"remote","url":"https://veganfit.es/mcp"}'

echo "== $shell: OAuth en limpio, aunque haya VEGANFIT_TOKEN en el entorno"
run -u VEGANFIT_MODE VEGANFIT_TOKEN="$token"
check "$oauth"
test ! -e "$tmp/opencode/veganfit-token"
for skill in veganfit-nutri veganfit-rutinas veganfit-cliente; do
  cmp "$root/plugins/veganfit-nutri/skills/$skill/SKILL.md" "$tmp/opencode/skills/$skill/SKILL.md"
done

echo "== $shell: modo token"
run VEGANFIT_MODE=token VEGANFIT_TOKEN="$token"
check '.mcp.veganfit.oauth == false and .mcp.veganfit.headers.Authorization == "Bearer {file:./veganfit-token}"'
test "$(cat "$tmp/opencode/veganfit-token")" = "$token"

echo "== $shell: de token a OAuth sin tocar lo ajeno"
jq '.mcp.otro = {"type":"remote","url":"https://example.com"} | .theme = "x"' "$tmp/opencode/opencode.json" >"$tmp/c" &&
  mv "$tmp/c" "$tmp/opencode/opencode.json"
run -u VEGANFIT_MODE -u VEGANFIT_TOKEN
check "$oauth"
check '.mcp.otro.url == "https://example.com" and .theme == "x"'
echo "OK"
