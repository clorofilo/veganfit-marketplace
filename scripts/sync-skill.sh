#!/usr/bin/env bash
# Copia el skill desde la fuente y regenera dist/veganfit-nutri-skill.zip.
# Uso: scripts/sync-skill.sh RUTA   (un SKILL.md o la carpeta que lo contiene)
set -euo pipefail
src=${1:?"uso: $0 RUTA_A_SKILL.md_O_SU_CARPETA"}
[ -d "$src" ] && src="$src/SKILL.md"
[ -f "$src" ] || { echo "No existe: $src" >&2; exit 1; }
grep -qx 'name: veganfit-nutri' <<<"$(head -n 5 "$src")" || { echo "No es el skill veganfit-nutri: $src" >&2; exit 1; }
root=$(cd "$(dirname "$0")/.." && pwd)
cp "$src" "$root/plugins/veganfit-nutri/skills/veganfit-nutri/SKILL.md"
python3 "$root/scripts/pack.py" skill
