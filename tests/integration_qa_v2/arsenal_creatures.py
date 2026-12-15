"""Static checks for the rig overlay. Pass the assembled distribution root."""
import json
import re
import struct
import sys
from pathlib import Path

sys.dont_write_bytecode = True
from arsenal_models import inspect, OUT, ROOT
from beasts import KINDS, beast

runtime = Path(sys.argv[1]) if len(sys.argv) > 1 else Path.cwd()
art = (ROOT/"scripts/expeditions_c/beast_art.gd").read_text()
table = json.loads(art.split("const FILES := ")[1].split("const OFFSETS")[0])
parts = set(re.findall(r'"([a-z]+)":Vector3', art))
assert len(table) == 12
assert set(table.values()) == parts == set(KINDS)-{"leader", "guardian"}
for file, part in table.items():
    doc = json.loads((runtime/f"assets/edran_creatures/{file}.gltf").read_text())
    anchor = "abdomen" if part == "spider" else "head"
    assert sum(n.get("name") == anchor for n in doc["nodes"]) == 1, file
    assert doc["nodes"][doc["scenes"][0]["nodes"][0]]["scale"] == [.0625]*3

shapes = set()
for part in KINDS:
    data = (OUT/"criaturas"/f"{part}.glb").read_bytes()
    assert data == beast(part)
    size = struct.unpack_from("<I", data, 12)[0]
    primitives = json.loads(data[20:20+size])["meshes"][0]["primitives"]
    assert len(primitives) <= 2
    shapes.add(inspect(data, "beast_"+part, check_origin=False)[0])
assert len(shapes) == 8
print("12 anclajes de criatura, 8 geometrías distintas y máximo dos superficies por ornamento.")
