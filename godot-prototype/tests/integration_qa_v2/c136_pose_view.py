"""Check shipped field model associations, animation channels and UI isolation offline."""
import json
from pathlib import Path
import re
import struct
from collections import Counter

root = Path(__file__).resolve().parents[2]
assets = root/"assets"
registry = json.loads((assets/"edran_creatures_v2/registry.json").read_text())
view = (root/"scripts/collection_view/collection.gd").read_text()
model = (root/"scripts/collection_view/model_preview.gd").read_text()
pose = (root/"scripts/integration_c/c136_pose_view.gd").read_text()
controls = json.JSONDecoder().raw_decode(pose.split('const CLIPS := ')[1])[0]
required = {"idle","walk","attack","defeat"}
assert len(registry["entries"])==79
files = set()
counts = Counter()
channels = 0
for identity, entry in registry["entries"].items():
    spec = registry["models"][entry["modelKey"]]
    assert identity.endswith("-"+entry["family"])
    source = root/spec["lods"][0]["resourcePath"].removeprefix("res://")
    assert source.is_file() and spec["scale"]>0
    file = assets/"edran_bestiary_c"/(source.stem+".glb")
    if file in files:
        continue
    files.add(file)
    raw = file.read_bytes()
    magic,version,size,chunk,kind = struct.unpack_from("<4sIII4s",raw)
    assert (magic,version,size,kind)==(b'glTF',2,len(raw),b'JSON')
    doc = json.loads(raw[20:20+chunk])
    names = set()
    for animation in doc["animations"]:
        key = re.split(r'[/_]',animation["name"])[-1]
        assert key in controls and key not in names
        names.add(key)
        counts[key]+=1
        assert animation["channels"]
        for channel in animation["channels"]:
            target = channel["target"]
            assert target["path"] in {"translation","rotation","scale"}
            assert 0<=target["node"]<len(doc["nodes"])
            sampler = animation["samplers"][channel["sampler"]]
            times = doc["accessors"][sampler["input"]]
            assert times["count"]>0 and times["max"][0]>0
            channels+=1
    assert names>=required,(file,names)
assert "if row.is_empty() or not _unlocked.has(row.id): return" in view
assert "_pose.reset()" in view and "_pose.select_creature(row.targetId)" in view
assert model.count("SubViewport.new()")==1 and "Registry.animation_player(_model)" in model
assert "_preview.restore_pose()" in pose and "_player.seek(" in pose
assert not re.search(r"\.loop_mode\s*=|\.receive_hit\(|\.damage\(|\.save\(|\.apply\(|\.add_animation\(",pose+model)
print(f'79 entries, {len(files)} distinct field models, {sum(counts.values())} clips, {channels} channels',dict(counts))
