"""Roster, timing and imported track checks. Does not run Godot."""
import json
import re
import struct
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
folder = ROOT / "scripts/expeditions_c"
motion = (folder / "enemy_motion.gd").read_text()
art = (folder / "enemy_fx.gd").read_text()
enemy = (ROOT / "scripts/enemy.gd").read_text()
registry = json.loads((ROOT / "assets/edran_creatures_v2/registry.json").read_text())
families = (ROOT / "scripts/encounter_core/creature_catalog.gd").read_text()
styles, times, source = [json.JSONDecoder().raw_decode(motion.split(f"const {name} := ")[1])[0]
                         for name in ("STYLES","TIMES","SOURCE")]
roster = set(re.findall(r'^\s*"([\w-]+)": \["', families, re.M))
roster.update(re.findall(r'^\s*\["([\w-]+)", "[^"]+", "(?:support|ranged)",',families,re.M))
assert len(styles)==27 and set(styles)==roster
assert len(times)==len(source) and times[0]==source[0]==0
assert times[-1]==1.32 and source[times.index(1.)]==.5 and source[-1]==1
for row in times,source:
    assert all(a<b for a,b in zip(row,row[1:]))
for identity, creature in registry["entries"].items():
    family = next(f for f in styles if identity.endswith("-"+f))
    assert family==creature["family"]
    gesture,motif,ink,highlight = styles[family]
    assert f'"{motif}"' in art, (family,motif)
    assert re.fullmatch("#[0-9a-f]{6}",ink) and ink!=highlight
assert len(set(tuple(value) for value in styles.values()))==len(styles)
assert all(word not in art for word in ["receive_hit(", "move_and_slide(", "damage(", "create_timer("])
assert "Attacks.contains(attack_plan,target.global_position)" in enemy
assert "Combat.clear_path(self,target)" in enemy
assert "_attack_art.release(self,hit," in enemy and "_attack_art.cancel(self)" in enemy
files = set()
tracks = 0
for model in registry["models"].values():
    for level in model["lods"]:
        path=ROOT/level["resourcePath"].removeprefix("res://")
        if path in files: continue
        files.add(path)
        raw=path.read_bytes()
        if path.suffix==".glb":
            assert raw[:4]==b'glTF'
            raw=raw[20:20+struct.unpack_from("<I",raw,12)[0]]
        doc=json.loads(raw)
        attacks=[a for a in doc["animations"] if re.search(r"(?:^|[_/])attack$",a["name"])]
        assert len(attacks)==1, path
        clip=attacks[0]
        assert clip["channels"]
        for channel in clip["channels"]:
            target=channel["target"]
            assert target["path"] in ("rotation","translation","scale")
            assert doc["nodes"][target["node"]]["name"]
            sampler=clip["samplers"][channel["sampler"]]
            assert doc["accessors"][sampler["input"]]["count"]>0
            tracks+=1
print(f'{len(styles)} familias y jefes, {len(registry["entries"])} entradas, {len(files)} recursos con ataque, {tracks} canales de transformación.')
