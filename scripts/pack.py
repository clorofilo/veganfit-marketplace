"""Empaqueta con fechas y permisos fijos: mismo contenido, mismo fichero.

pack.py skill       genera un zip por skill: dist/<skill>-skill.zip (nutri, rutinas y cliente)
pack.py check       comprueba que esos zips coinciden con los skills del plugin
pack.py mcpb        genera dist/veganfit.mcpb
"""

import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKILLS_DIR = ROOT / "plugins/veganfit-nutri/skills"
SKILLS = ("veganfit-nutri", "veganfit-rutinas", "veganfit-cliente")


def skill_files(name):
    """(zip, entrada, fuente). claude.ai exige que la carpeta del skill sea la raíz del zip."""
    return ROOT / f"dist/{name}-skill.zip", f"{name}/SKILL.md", SKILLS_DIR / name / "SKILL.md"


def write_zip(path, files):
    path.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(path, "w") as archive:
        for name, source in files:
            info = zipfile.ZipInfo(name, date_time=(1980, 1, 1, 0, 0, 0))
            info.external_attr = 0o100644 << 16
            info.compress_type = zipfile.ZIP_DEFLATED
            archive.writestr(info, source.read_bytes())


def skill():
    for name in SKILLS:
        path, entry, source = skill_files(name)
        write_zip(path, [(entry, source)])


def check():
    found = sorted(path.name for path in SKILLS_DIR.iterdir())
    if found != sorted(SKILLS):
        sys.exit(f"Los skills del plugin no son los que se empaquetan: {found}")
    for name in SKILLS:
        path, entry, source = skill_files(name)
        if not path.is_file():
            sys.exit(f"Falta {path.name}: ejecuta scripts/sync-skill.sh")
        with zipfile.ZipFile(path) as archive:
            if archive.namelist() != [entry] or archive.read(entry) != source.read_bytes():
                sys.exit(f"{path.name} no coincide con el skill del plugin: ejecuta scripts/sync-skill.sh")
        print(f"{path.name} coincide con el skill del plugin.")


def mcpb():
    write_zip(ROOT / "dist/veganfit.mcpb", [
        ("manifest.json", ROOT / "desktop/manifest.json"),
        ("server/index.js", ROOT / "desktop/server/index.js"),
        ("LICENSE", ROOT / "LICENSE"),
    ])


if __name__ == "__main__":
    {"skill": skill, "check": check, "mcpb": mcpb}[sys.argv[1]]()
