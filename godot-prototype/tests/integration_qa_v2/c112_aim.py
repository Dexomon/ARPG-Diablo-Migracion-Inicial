"""Offline catalog checks and independent geometry reference, not a physics run."""
import json
import math
import re
from pathlib import Path
from itertools import permutations

root = Path(__file__).resolve().parents[2] / "scripts"
catalog = json.loads((root/"skill_core/catalog.json").read_text())
classes = (root/"character/class_catalog.gd").read_text()
player = (root/"player.gd").read_text()
flights = (root/"integration/basic_ranged_flights.gd").read_text()
skills = (root/"integration/skill_runtime.gd").read_text()
trace = (root/"integration_c/c112_trajectory.gd").read_text()
assert "if not _attack_has_point or _attack_target_id != 0:" in player
assert player.index("_attack_has_point=true") < player.index("_attack_target_id=aimed.targetId")
for name in ("cancel_test_combat", "reset_expedition"):
    block = player.split("func " + name + "(", 1)[1].split("\nfunc ", 1)[0]
    assert "_attack_has_point=false" in block and "clear_basic_flights()" in block
assert 'feedback.combat_text("Fallo"' in player
assert flights.index("_retire(slot)") < flights.index("resolver.call(target)")
assert "Trajectory.sweep(" in skills and "f.excluded.append(" not in skills
assert "ray.hit_from_inside = true" in trace and "excluded.append(body)" in trace

cases = set()
for name, entry in catalog.items():
    cls = "paladín" if name == "paladin" else name
    spec = json.loads(re.search(r'^\s*"' + cls + r'":(\{.*\})', classes, re.M)[1])
    assert spec["reach"] >= 1.3
    if spec["shape"] == "single":
        assert spec["reach"] == 64 and '"' + cls + '":' in flights
    for row in entry["skills"][:2]:
        skill = row["skill"]
        assert skill["cls"] == name and skill["unlockLevel"] <= 70
        for rune in row["runes"]:
            assert rune["skillId"] == skill["id"] and rune["unlockLevel"] <= 70
            cases.add((cls, skill["id"], rune["index"]))
assert len(cases) == 70 and len(catalog) == 7

# A decoy inside the old cone (65 degrees) is outside the physical ray.
for i in range(20):
    x, z = (-1 if i % 2 else 1) * (.6 + .1*i), 3
    assert math.degrees(math.atan2(abs(x), z)) < 65 and math.hypot(x, z) < 10
    assert abs(x) > .35

# Contact intervals of two capsules and a thin wall, in metres.
bodies = [(.07, .77, "front"), (.82, .88, "wall"), (.97, 1.67, "rear")]
def sweep(scene, step, pierce):
    result = []
    start = 0.
    while start < 2:
        end = start + step
        for a, b, key in sorted(scene):
            if b < start or a > end or key in result:
                continue
            result.append(key)
            if key == "wall" or not pierce:
                return result
        start = end
    return result

for scene in permutations(bodies):
    for hz in (10, 30, 60, 120):
        step = 360/32/hz
        assert sweep(scene, step, True) == ["front", "wall"]
        assert sweep(scene, step, False) == ["front"]
        assert sweep([r for r in scene if r[2] != "wall"], step, True) == ["front", "rear"]
print("offline: 70 catalog/rune pairs, 20 off-axis rays, 72 contact references")
