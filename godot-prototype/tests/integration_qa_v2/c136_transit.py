"""Offline reference for both transit tabs. No runtime or authorization claims."""
import json
import re
from collections import deque
from itertools import product, combinations
from pathlib import Path

root = Path(__file__).resolve().parents[2]/"scripts"


def source(path):
    return (root/(path+".gd")).read_text()


def data(path, key):
    return json.JSONDecoder().raw_decode(re.split(r"const "+key+r"\s*:?=\s*",source(path))[1])[0]


transit = "integration/settlement/transit_catalog"
world = "world_core/world_catalog"
atlas = "waypoint_view/route_graph"
net = source("integration/settlement/transit_view")
policy = source("integration_c/c136_transit_guide")
view = source("waypoint_view/waypoint_view")
places = data("integration_c/encargo_settlements","PLACES")
regions = data(world,"DISPLAY_NAMES")
hubs = data(transit,"REFUGES")
assert len(hubs)==5 and len(places)==25 and len(regions)==35
assert len(set(row["square"] for row in places.values()))==25
available = set()
for act in range(5):
    available.add("town" if not act else f"refuge/{act}")
    available.add(f"f{act}")
    for prefix in data(transit,"PREFIXES"):
        key = prefix+str(act)
        assert key in places and key in regions
        available.add("village/"+key)
assert len(available)==35 and len(available | regions.keys())==65
assert 'if row.unlocked and not place.is_empty()' in policy
assert 'World.get_gate(' in policy and 'World.list_neighbors(' in policy
assert 'not _known(rows,neighbor)' in policy
assert '_sent_revision = revision' in net and net.index('_go.disabled = true') < net.index('request.call(')
assert 'Guide.route(' in view and 'visibility_changed.connect(_cancel_hidden)' in view
assert not re.search(r"\.save\(|\.travel\(|_network_request\(|FileAccess|\.unlock\(",policy+net+view)

# Compare schematic edges with the world catalog's prescribed branch structure.
edges = {frozenset(edge) for edge in data(atlas,"EDGES")}
expected = {frozenset(pair) for pair in ["fc","fh","fl","fr","cm","hs"]}
assert edges == expected | {frozenset(("town","f"))}
assert frozenset("fm") not in edges and frozenset("fs") not in edges
points = {k:(float(x),float(y)) for k,x,y in re.findall(
    r'"(\w)":Vector2\(([^,]+),([^)]+)\)',net.split("const REGIONAL =")[1].split("}",1)[0])}
assert set(points)==set(data(world,"PREFIXES"))
town_points = [(float(x),float(y)) for x,y in re.findall(
    r'Vector2\(([^,]+),([^)]+)\)',net.split("const POINTS=")[1].split("]",1)[0])]
assert len(town_points)==7
geometry = 0
for width,height in product([440,550,605,660,900,1250],[235,260,350,480,720]):
    for positions,ratio in [(points.values(),.20),(town_points,.30)]:
        bw,bh = min(216,width*ratio),min(56,height*.21)
        boxes = [(x*width,y*height) for x,y in positions]
        for x,y in boxes:
            assert bw*.5<=x<=width-bw*.5 and bh*.5<=y<=height-bh*.5
        for (x,y),(u,v) in combinations(boxes,2):
            assert abs(x-u)>=bw or abs(y-v)>=bh
        geometry += 1

graph = {z:set() for z in ["town",*regions]}


def connect(a,b):
    graph[a].add(b)
    graph[b].add(a)


for act in range(5):
    for a,b in expected:
        connect(a+str(act),b+str(act))
    connect("town",f"f{act}")
    if act:
        connect(f"f{act-1}",f"f{act}")


def paths(known,start):
    seen = {start: [start]}
    queue = deque([start])
    while queue:
        here = queue.popleft()
        for n in sorted(graph[here] & known):
            if n not in seen:
                seen[n] = seen[here]+[n]
                queue.append(n)
    return seen


cases = 0
for missing in [None,*graph]:
    allowed = set(graph)-{missing}
    for origin in allowed:
        routed = paths(allowed,origin)
        if missing is None:
            assert set(routed)==allowed
        for target in allowed:
            route = routed.get(target,[])
            assert set(route)<=allowed
            if route:
                assert route[0]==origin and route[-1]==target
                assert all(b in graph[a] for a,b in zip(route,route[1:]))
            cases += 1
assert "m0" not in paths({"f0","m0"},"f0")
assert paths({"f0","c0","m0"},"f0")["m0"]==["f0","c0","m0"]
print(f"C136 transit: 35 standard / 65 Admin stops, {geometry} diagram bounds, {cases} reference discovery cases")
