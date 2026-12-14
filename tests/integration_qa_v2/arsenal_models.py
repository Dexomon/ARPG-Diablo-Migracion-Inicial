"""Check binary GLB data independently from its generator. No game runtime."""
import hashlib
import json
import math
from pathlib import Path
import struct
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.dont_write_bytecode = True
sys.path.insert(0, str(ROOT / "tools/arsenal_c"))
from generate import OUT, FAMILIES, model


def inspect(data, key, check_origin=True):
    tag, version, size, n, chunk = struct.unpack_from("<4sIII4s", data)
    assert (tag, version, size, chunk) == (b"glTF", 2, len(data), b"JSON")
    doc = json.loads(data[20:20+n])
    length, chunk = struct.unpack_from("<I4s", data, 20+n)
    blob = data[28+n:]
    assert doc["nodes"] == [{"name": key, "mesh": 0}]
    assert length == len(blob) == doc["buffers"][0]["byteLength"] and chunk == b"BIN\0"
    points = []
    for part in doc["meshes"][0]["primitives"]:
        assert part["material"] in range(len(doc["materials"]))
        acc, normals = [doc["accessors"][part["attributes"][k]] for k in ("POSITION", "NORMAL")]
        view = doc["bufferViews"][acc["bufferView"]]
        assert normals["bufferView"] == acc["bufferView"] and normals["byteOffset"] == 12
        assert acc["count"] == normals["count"] and acc["count"] % 3 == 0
        assert view["byteStride"] == 24 and view["byteLength"] == 24*acc["count"]
        vertices = []
        for i in range(acc["count"]):
            xyz = struct.unpack_from("<6f", blob, view["byteOffset"]+24*i)
            assert all(math.isfinite(t) for t in xyz) and abs(math.hypot(*xyz[3:])-1) < 1e-6
            vertices.append(xyz[:3])
            if i % 3 == 2:
                a, b, c = vertices[-3:]
                u, v = [[w-z for w, z in zip(p, a)] for p in (b, c)]
                normal = [u[j-2]*v[j-1]-u[j-1]*v[j-2] for j in range(3)]
                assert sum(x*y for x, y in zip(normal, xyz[3:])) > 1e-10
        for name, op in (("min", min), ("max", max)):
            assert math.dist(acc[name], [op(axis) for axis in zip(*vertices)]) < 1e-6
        points += vertices
    if check_origin:
        assert all(min(axis) < 0 < max(axis) for axis in zip(*points))
    return hashlib.sha256(repr(sorted(set(points))).encode()).digest(), len(points)//3


catalog = (ROOT/"scripts/items/catalog.gd").read_text()
rows = json.loads(catalog.split("const WEAPONS = ")[1].split("const ARMOR")[0])
assert tuple(row[0] for row in rows) == FAMILIES
assert len(set(cls for row in rows for cls in row[2])) == 7
assert len(list(OUT.glob("*.glb"))) == 33
shapes, counts = set(), []
for item in FAMILIES:
    for i in range(3):
        key = f"{item}_{i}"
        binary = (OUT/f"{key}.glb").read_bytes()
        assert binary == model(item, i)
        shape, count = inspect(binary, key)
        assert shape not in shapes
        shapes.add(shape)
        counts.append(count)
print(f"{len(shapes)} GLB únicos y reproducibles, 11 familias, 7 clases, {min(counts)}–{max(counts)} triángulos.")
