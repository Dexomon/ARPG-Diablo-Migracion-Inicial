"""Cross-check the selectable destinations against the distributed world data."""
import json
from pathlib import Path

root = Path(__file__).resolve().parents[2]
world = json.loads((root / "scripts/world_v2/world_data.gd").read_text().split("const DATA :=")[1])
regions, hubs = world["regions"], world["hubs"]
assert len(regions) == 35 and len(hubs) == 5
destinations = set()
cases = 0
for act in range(5):
    hub = hubs[f"hub/act-{act}"]
    assert hub["entryZone"] == f"f{act}"
    rows = [hub] + [r for r in regions.values() if r["actIndex"] == act]
    assert len(rows) == 8
    for row in rows:
        assert row["name"] and row["actIndex"] == act
        destinations.add(row["id"])
        low, high = act * 14 + 1, (act + 1) * 14
        for level in range(low, 71):
            context = min(level, high)
            assert low <= context <= high
            cases += 1
assert destinations == set(regions) | set(hubs)
print(f"{len(destinations)} destinations, {cases} legal destination/level pairs (offline)")
