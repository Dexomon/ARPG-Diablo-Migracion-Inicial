"""Independent geometry check using the actual pilot catalogue and visual anchors."""
from pathlib import Path
import itertools
import json
import math

scripts = Path(__file__).resolve().parents[2] / "scripts"
source = "\n".join((scripts / name).read_text() for name in (
    "passives/atlas_catalog.gd", "ui/atlas_orbits.gd", "ui/passive_graph_view.gd"))


def literal(key):
    return json.JSONDecoder().raw_decode(source.split("const "+key+" := ", 1)[1])[0]


points, radii = {}, {}
for node in literal("NODES"):
    region, key = node["region"], node["id"]
    i = 0 if "root" in node else int(key.split("-")[-1])
    if region < 8:
        x, y = literal("PETAL")[i]
        p = complex(x, -y)
        angle = (region - 4) * math.pi / 4
    elif i <= 7:
        p = -167j if region == 8 else -263j
        angle = (i - 4) * math.pi / 4 + (-.13 if region == 8 else .13)
    else:
        p = complex(*literal("INNER" if region == 8 else "OUTER")[i - 8])
        angle = 0
    points[key] = p * complex(math.cos(angle), math.sin(angle))
    radii[key] = literal("RADII")[node["kind"]]

assert len(points) == 127 and len(literal("EDGES")) == 151
for i, j in itertools.combinations(points, 2):
    assert abs(points[i] - points[j]) >= radii[i] + radii[j] + 8, (i, j)
for a, b in literal("EDGES"):
    delta = points[b] - points[a]
    for key, p in points.items():
        if key in (a, b):
            continue
        t = (p - points[a]) / delta
        if 0 < t.real < 1:
            assert abs(t.imag * delta) > radii[key] + 4, (a, b, key)
print("127 nodes, 151 connections, no overlapping nodes or lines through unrelated nodes")
