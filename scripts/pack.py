"""Empaqueta con fechas y permisos fijos: mismo contenido, mismo fichero.

pack.py skill       genera dist/veganfit-nutri-skill.zip
pack.py check       comprueba que ese zip coincide con el skill del plugin
pack.py mcpb        genera dist/veganfit.mcpb
"""

import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILL = ROOT / "plugins/veganfit-nutri/skills/veganfit-nutri/SKILL.md"
SKILL_ZIP = ROOT / "dist/veganfit-nutri-skill.zip"
SKILL_ENTRY = "veganfit-nutri/SKILL.md"  # claude.ai exige que la carpeta del skill sea la raíz del zip


def write_zip(path, files):
    path.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(path, "w") as archive:
        for name, source in files:
            info = zipfile.ZipInfo(name, date_time=(1980, 1, 1, 0, 0, 0))
            info.external_attr = 0o100644 << 16
            info.compress_type = zipfile.ZIP_DEFLATED
            archive.writestr(info, source.read_bytes())


def skill():
    write_zip(SKILL_ZIP, [(SKILL_ENTRY, SKILL)])


def check():
    with zipfile.ZipFile(SKILL_ZIP) as archive:
        if archive.namelist() != [SKILL_ENTRY] or archive.read(SKILL_ENTRY) != SKILL.read_bytes():
            sys.exit("El zip no coincide con el skill del plugin: ejecuta scripts/sync-skill.sh")
    print("El zip coincide con el skill del plugin.")


def mcpb():
    write_zip(ROOT / "dist/veganfit.mcpb", [
        ("manifest.json", ROOT / "desktop/manifest.json"),
        ("server/index.js", ROOT / "desktop/server/index.js"),
        ("LICENSE", ROOT / "LICENSE"),
    ])


if __name__ == "__main__":
    {"skill": skill, "check": check, "mcpb": mcpb}[sys.argv[1]]()
