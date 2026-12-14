"""Check the movement table and independent selection model, without running GDScript."""
import hashlib
import json
import re
from collections import Counter
from itertools import product
from pathlib import Path

root = Path(__file__).resolve().parents[2] / 'scripts'
source = (root / 'expeditions_c/encounter_rhythm.gd').read_text(encoding='utf-8')
table = json.loads(source.split('const PATTERNS := ', 1)[1].split('\nconst ', 1)[0])
assert len(table) == len({row["name"] for row in table.values()}) == 8
for row in table.values():
    assert row["hint"] and 0 <= row["arc"] < 1
    assert row["beats"][0] == 0
    assert all(isinstance(t, int) and 0 <= t <= 2800 for t in row["beats"])
normal, elite = [json.loads(item) for item in re.findall(r'options (?:=|:=) (\[.*?\])',source)]
assert set(normal + elite + ['screen']) == set(table)
assert not set(normal).intersection(elite)
world = json.loads((root/'world_v2/world_data.gd').read_text(encoding='utf-8').split('const DATA :=')[1])
counts = Counter()
for zone, index, seed, options in product(world["regions"], range(10), (0, 42, 4294967295),
                                          (normal, elite, normal + ['screen'])):
    key = f"pack-v2/{zone}/{index}/{seed}/formation"
    choice = int(hashlib.sha256(key.encode()).hexdigest()[:6], 16) % len(options)
    counts[options[choice]] += 1
assert set(counts) == set(table)
print(f"Modelo independiente de selección: {sum(counts.values())} combinaciones, {dict(counts)}")
