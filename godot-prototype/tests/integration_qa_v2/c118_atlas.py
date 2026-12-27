"""Independent weighted reachability with key cap. Does not execute GDScript."""
from collections import defaultdict
from heapq import heappop, heappush
import json
from pathlib import Path

root = Path(__file__).resolve().parents[2] / "scripts"
catalog = (root/"passives/atlas_catalog.gd").read_text()
def rows(name):
    return json.JSONDecoder().raw_decode(catalog.split("const "+name+" := ", 1)[1])[0]

nodes = {n["id"]: n for n in rows("NODES")}
roots = {key for key, node in nodes.items() if "root" in node}
assert len(roots) == 7 and len(nodes) == 127
edges = defaultdict(set)
for a,b in rows("EDGES"):
    edges[a].add(b)
    edges[b].add(a)

def best(start):
    heap = [(0, 0, start)]
    visited = set()
    costs = {}
    while heap:
        cost, keys, key = heappop(heap)
        if (key, keys) in visited:
            continue
        visited.add((key, keys))
        costs.setdefault(key, cost)
        for dest in edges[key] - roots:
            n = nodes[dest]
            used = keys + (n["kind"] == "clave")
            if used <= 3:
                heappush(heap, (cost+n["cost"], used, dest))
    del costs[start]
    return costs

for root_id in sorted(roots):
    costs = best(root_id)
    assert set(costs) == nodes.keys() - roots and min(costs.values()) == 1
    assert any(nodes[key]["kind"] == "menor" and nodes[key]["cost"] == 1 for key in edges[root_id])
    print(root_id, [sum(c <= level for c in costs.values()) for level in (1,35,70)])
assert "hierro-2" not in edges["raiz-guerrero"] and "hierro-2" in edges["hierro-1"]
authority = (root/"integration/passive_authority.gd").read_text()
preview = authority.split("func preview_change(",1)[1].split("\nfunc ",1)[0]
assert "_accept(" not in preview and "changed.emit" not in preview
assert "Effects.contributions(candidate)" in preview and authority.count("_route_candidate(") == 3
assert "_atlas.refund(" in preview and "_atlas.reset(" in preview
panel = (root/"ui/passive_panel.gd").read_text()
assert "_refund.disabled = not owned or preview.is_empty()" in panel
assert "Delta.compare(before, after)" in panel
print("840 weighted routes, 21 class/level budgets, preview wiring")
