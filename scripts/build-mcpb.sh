#!/usr/bin/env bash
# Construye dist/veganfit.mcpb (extensión de Claude Desktop). Necesita python3 y node (npx).
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd)
npx --yes @anthropic-ai/mcpb@2.1.2 validate "$root/desktop/manifest.json"
python3 "$root/scripts/pack.py" mcpb
sha256sum "$root/dist/veganfit.mcpb"
