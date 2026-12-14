"""Read model hierarchies in the actual distribution. Does not run Godot."""
import json
import struct
import sys
from pathlib import Path

sys.dont_write_bytecode = True
from arsenal_models import inspect, OUT
from insignia import CLASSES, crest, regalia

runtime = Path(sys.argv[1]) if len(sys.argv) > 1 else Path.cwd()
for cls in CLASSES:
    for part in ([""] if cls == "guerrero" else ["", "diadema", "hombro"]):
        name = (part + "_" if part else "") + cls
        data = (OUT/"insignias"/f"{name}.glb").read_bytes()
        assert data == (regalia(cls, part) if part else crest(cls))
        inspect(data, name if part else "insignia_"+name)
    if cls == "guerrero":
        glb = (runtime/"assets/models/warrior_reference.glb").read_bytes()
        doc = json.loads(glb[20:20+struct.unpack_from("<I", glb, 12)[0]])
        nodes = {n.get("name"): n for n in doc["nodes"]}
        assert all(k in nodes for k in ("hand_R", "socket_hand_R", "socket_chest", "eq_weapon_mandoble"))
        assert any(doc["nodes"][i]["name"] == "socket_hand_R" for i in nodes["hand_R"]["children"])
        continue
    doc = json.loads((runtime/f"assets/edran_creatures/class-{cls}.gltf").read_text())
    nodes = {n.get("name"): n for n in doc["nodes"]}
    assert all(k in nodes for k in ("handR", "handL", "armR", "armL", "head", "torso"))
    assert set(a["name"].split("/")[-1] for a in doc["animations"]) >= {"attack", "walk", "dodge"}
    fixed = [i for i, node in enumerate(doc["nodes"]) if node["name"].startswith("weapon-")]
    attached = [i for hand in ("handR", "handL") for i in nodes[hand]["children"] if i in fixed]
    assert sorted(fixed) == sorted(attached) and len(fixed) == (2 if cls in ("asesino","monje") else 1)
print("7 jerarquías, 19 adornos y 6 clips de esquiva verificados sobre los archivos de distribución.")
