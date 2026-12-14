"""Independent access model for a fresh journey. Does not execute the game."""
from pathlib import Path
from collections import deque
import json
import re

scripts = Path(__file__).resolve().parents[2] / "scripts"
data = json.loads((scripts / "world_v2/world_data.gd").read_text(encoding="utf-8").split("const DATA :=")[1])
catalog = (scripts / "region_core/region_catalog.gd").read_text(encoding="utf-8")
profiles = json.loads(catalog.split("const PROFILES := ", 1)[1].split("const PROPS", 1)[0])
assert len(profiles) == 5
assert re.search(r'"minLevel": act \* 14 \+ 1, "maxLevel": \(act \+ 1\) \* 14',catalog)
regions = data["regions"]
hubs = data["hubs"]
edges = {k: set() for k in regions.keys() | hubs.keys()}
for a,b in data["edges"]:
    if a in edges and b in edges:
        edges[a].add(b)
        edges[b].add(a)


def levels_for(level):
    return {key: min(level,(r["actIndex"]+1)*14) for key,r in regions.items()
            if level >= r["actIndex"]*14+1}


def distance_map(allowed, goals):
    distances = {loc:0 for loc in goals}
    queue = deque(goals)
    while queue:
        curr = queue.popleft()
        for near in edges[curr] & allowed:
            if near not in distances:
                distances[near] = distances[curr] + 1
                queue.append(near)
    return distances


checks = empty = 0
for level in range(1,71):
    contexts = levels_for(level)
    allowed = set(contexts) | {k for k,h in hubs.items() if h["entryZone"] in contexts}
    assert "town" not in allowed
    goals = {"return":set(hubs) & allowed}
    for target in ("élite","frágil","normal","resistente"):
        goals[target] = {k for k in contexts if target in profiles[regions[k]["actIndex"]]}
    for target,levels in (("crypt",range(1,10)),("ruins",range(10,20)),("caverns",range(20,71))):
        goals[target] = {k for k,n in contexts.items() if k.startswith("r") and n in levels}
    if level == 1:
        assert not goals["élite"] and goals["crypt"] == {"r0"}
    if level == 15:
        assert goals["élite"] and not goals["crypt"]
    for name,targets in goals.items():
        distances = distance_map(allowed,targets)
        if not targets:
            assert not distances
            empty += len(allowed)
            continue
        assert set(distances) == allowed
        for loc in allowed:
            if loc not in targets:
                assert any(distances[near] == distances[loc] - 1 for near in edges[loc] & allowed)
            checks += 1
print(f"70 niveles, {checks} combinaciones con ruta potencial y {empty} sin región compatible")
