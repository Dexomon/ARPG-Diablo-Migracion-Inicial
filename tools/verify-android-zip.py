"""Check a downloadable Edran archive, including the gates for character creation."""
from configparser import ConfigParser
from hashlib import sha256
import json
import re
import sys
from zipfile import ZipFile


def verify(archive):
    projects = [p for p in archive.namelist() if p.split("/")[-1] == "project.godot"]
    if len(projects) != 1:
        raise ValueError("Se esperaba un solo project.godot")
    root = projects[0][:-len("project.godot")]
    files = {p[len(root):] for p in archive.namelist() if p.startswith(root)}
    config = ConfigParser(interpolation=None)
    # The version header above [application] is not an INI section.
    config.read_string("[header]\n" + archive.read(projects[0]).decode("utf8"))
    missing = [k for k in ("calibrated_combat", "loot2_enabled")
               if config.get("edran", k, fallback="") != "true"]
    if missing:
        raise ValueError("Proyecto sin montar. Faltan en [edran] " + ", ".join(missing))
    if config.get("application", "run/main_scene").strip('"') != "res://scenes/start_menu.tscn":
        raise ValueError("Escena de entrada incorrecta")
    required = {
        "scenes/start_menu.tscn", "scenes/refuge_start.tscn", "scripts/ui/title_router.gd",
        "scripts/character_lobby/creation_panel.gd", "scripts/character/profile_factory.gd",
        "scripts/character/character_roster.gd", "scripts/integration_c/encargo_touch_deck.gd",
        "scripts/integration_c/encargo_touch_input.gd", "INSTALL_MANIFEST.json",
        "balance/character.gd", "balance/curves.gd", "loot/cube_api.gd",
        "loot/sets_api.gd", "loot/powers_api.gd",
    }
    for path in files:
        if path.startswith(("scripts/", "balance/", "loot/")) and path.endswith(".gd"):
            required.update(re.findall(r'res://((?:balance|loot)/[\w/]+\.gd)', archive.read(root+path).decode()))
    if required - files:
        raise ValueError("Faltan archivos " + str(sorted(required - files)))
    manifest = json.loads(archive.read(root+"INSTALL_MANIFEST.json"))
    if not (manifest["loot2Enabled"] and manifest["calibratedCombat"] and manifest["namedCharacterCreation"]):
        raise ValueError("Manifiesto sin creación de personajes")
    for path, digest in manifest["files"].items():
        if sha256(archive.read(root+path)).hexdigest() != digest:
            raise ValueError("Contenido distinto del manifiesto en " + path)
    damaged = archive.testzip()
    if damaged is not None:
        raise ValueError("Error CRC en " + damaged)
    print(f"OK {projects[0]} · {len(required)} requisitos · {len(manifest['files'])} archivos verificados")


if __name__ == "__main__":
    if len(sys.argv) != 2:
        sys.exit("Uso: python3 verify-android-zip.py Edran.zip")
    with ZipFile(sys.argv[1]) as package:
        try:
            verify(package)
        except (ValueError, KeyError) as error:
            sys.exit(str(error))
