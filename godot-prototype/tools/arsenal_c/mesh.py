"""Small flat-shaded GLB writer for Edran. XY front, Y up, units in metres."""
import json
import math
import struct
from collections import defaultdict

# sRGB, metalness, roughness. Last material is the light of the stone.
PALETTES = (
    ("292035", "9d5650", "e6a04f", "fff1ba", "ff572d"),
    ("102137", "35678b", "83c9dd", "d5fff7", "1cffe2"),
    ("211630", "634079", "bfa0d1", "ffe6d2", "fc57cb"),
)


def cross(a, b, c):
    return (b[0]-a[0])*(c[1]-a[1]) - (c[0]-a[0])*(b[1]-a[1])


def tessellate(points):
    """Ear clipping for simple counter-clockwise panels with concave edges."""
    ids = list(range(len(points)))
    while len(ids) > 2:
        for index, b in enumerate(ids):
            a, c = ids[index-1], ids[(index+1) % len(ids)]
            edges = ((a, b), (b, c), (c, a))
            if cross(points[a], points[b], points[c]) < 1e-10:
                continue
            if any(all(cross(points[i], points[j], points[p]) >= -1e-10
                       for i, j in edges) for p in ids if p not in (a, b, c)):
                continue
            yield a, b, c
            ids.pop(index)
            break
        else:
            raise ValueError(f"Invalid outline {points}")


def material(idx, style):
    rgb = [
        (v/255)**2.2 for v in bytes.fromhex(PALETTES[style][idx])]
    data = {"name": ("Obsidiana", "Esmalte", "Metal", "Filo", "Lumbre")[idx],
            "pbrMetallicRoughness": {"baseColorFactor": rgb + [1],
                                     "metallicFactor": (0.26, 0.45, 0.62, 0.42, 0.1)[idx],
                                     "roughnessFactor": (0.6, 0.36, 0.32, 0.27, 0.2)[idx]}}
    if idx == 4:
        data["emissiveFactor"] = rgb
    return data


class Mesh:
    def __init__(self):
        self.faces = defaultdict(list)

    def tri(self, m, a, b, c):
        u, v = [[p[i]-a[i] for i in range(3)] for p in (b, c)]
        n = [u[i-2]*v[i-1] - u[i-1]*v[i-2] for i in range(3)]
        length = math.hypot(*n)
        if length < 1e-10:
            raise ValueError(f"Degenerate face {a} {b} {c}")
        self.faces[m].extend((p, [w/length for w in n]) for p in (a, b, c))

    def quad(self, m, a, b, c, d):
        self.tri(m, a, b, c)
        self.tri(m, a, c, d)

    def panel(self, m, points, depth=.038, side=0):
        if sum(cross((0, 0), points[i-1], p) for i, p in enumerate(points)) < 0:
            points = points[::-1]
        front, back = [[(*p, z) for p in points] for z in (depth, -depth)]
        for a, b, c in tessellate(points):
            self.tri(m, front[a], front[b], front[c])
            self.tri(m, back[c], back[b], back[a])
        for i in range(len(points)):
            self.quad(side, back[i-1], back[i], front[i], front[i-1])

    def rod(self, m, a, b, r, end=None, count=8):
        """Tapered polygonal sweep in XY with closed ends."""
        dx, dy = b[0]-a[0], b[1]-a[1]
        norm = math.hypot(dx, dy)
        rings = []
        for p, radius in ((a, r), (b, r if end is None else end)):
            rings.append([(p[0]-dy/norm*radius*math.cos(i*math.tau/count),
                           p[1]+dx/norm*radius*math.cos(i*math.tau/count),
                           radius*math.sin(i*math.tau/count)) for i in range(count)])
        x, y = rings
        for i in range(count):
            self.quad(m, x[i-1], x[i], y[i], y[i-1])
            self.tri(m, (*a, 0), x[i], x[i-1])
            self.tri(m, (*b, 0), y[i-1], y[i])

    def hoop(self, m, x, y, rx, ry, width, start=0, stop=360, count=16):
        def point(i, delta):
            t = math.radians(start + (stop-start)*i/count)
            return (x+(rx-delta)*math.cos(t), y+(ry-delta)*math.sin(t))
        for i in range(count):
            self.panel(m, [point(i, 0), point(i+1, 0), point(i+1, width),
                           point(i, width)], width*.68, m)

    def jewel(self, x, y, r, depth=.068, stretch=1.36, m=4):
        for sign in (-1, 1):
            ring = [(x+dx*r, y+dy*r*stretch, sign*depth)
                    for dx, dy in ((1, 0), (0, 1), (-1, 0), (0, -1))][::sign]
            for i, p in enumerate(ring):
                q = ring[i-1]
                self.tri(m, q, p, (x, y, sign*(depth+r*.76)))
                self.quad(2, (*q[:2], 0), (*p[:2], 0), p, q)

    def encode(self, name, style):
        buf = bytearray()
        views, accessors, parts = [], [], []
        for mat, data in sorted(self.faces.items()):
            view = len(views)
            views.append(dict(buffer=0, byteOffset=len(buf), byteLength=24*len(data),
                              byteStride=24, target=34962))
            for point, normal in data:
                buf.extend(struct.pack("<6f", *point, *normal))
            axes = list(zip(*(x[0] for x in data)))
            acc = dict(bufferView=view, componentType=5126, count=len(data), type="VEC3")
            parts.append(dict(material=mat, attributes=dict(POSITION=len(accessors),
                                                            NORMAL=len(accessors)+1)))
            accessors.extend((dict(acc, min=list(map(min, axes)), max=list(map(max, axes))),
                              dict(acc, byteOffset=12)))
        scene = dict(asset=dict(version="2.0", generator="Edran / C"), scene=0,
                     scenes=[dict(nodes=[0])], nodes=[dict(name=name, mesh=0)],
                     meshes=[dict(primitives=parts)], buffers=[dict(byteLength=len(buf))],
                     materials=[material(i, style) for i in range(5)],
                     bufferViews=views, accessors=accessors)
        header = json.dumps(scene, separators=(",", ":")).encode()
        header += b" " * (-len(header) % 4)
        return (struct.pack("<4sIII4s", b"glTF", 2, 28+len(header)+len(buf),
                            len(header), b"JSON") + header + struct.pack("<I4s", len(buf), b"BIN\0") + buf)
