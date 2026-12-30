#!/usr/bin/env bash
# Copia un skill (veganfit-nutri, veganfit-rutinas o veganfit-cliente) desde la fuente y regenera los zips de dist/.
# Uso: scripts/sync-skill.sh RUTA   (un SKILL.md o la carpeta que lo contiene)
set -euo pipefail
src=${1:?"uso: $0 RUTA_A_SKILL.md_O_SU_CARPETA"}
[ -d "$src" ] && src="$src/SKILL.md"
[ -f "$src" ] || { echo "No existe: $src" >&2; exit 1; }
name=$(head -n 5 "$src" | sed -n 's/^name: //p')
case $name in
  veganfit-nutri | veganfit-rutinas | veganfit-cliente) ;;
  *) echo "No es el skill veganfit-nutri, veganfit-rutinas ni veganfit-cliente: $src" >&2; exit 1 ;;
esac
root=$(cd "$(dirname "$0")/.." && pwd)
mkdir -p "$root/plugins/veganfit-nutri/skills/$name"
cp "$src" "$root/plugins/veganfit-nutri/skills/$name/SKILL.md"
python3 "$root/scripts/pack.py" skill
