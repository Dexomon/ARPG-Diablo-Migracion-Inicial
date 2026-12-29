#!/usr/bin/env python3
"""Original Edran tile art. Python stdlib; toroidal lattice, no inputs or downloads."""
import hashlib
import json
import math
import random
import struct
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2] / "assets/edran_world_textures"
N = 256
# id, motif, dark, mid, highlight, roughness, world tile metres (UV authored by caller)
ROWS = [
    ("bark", "bark", "24201b", "64513b", "978164", .95, 1.2),
    ("leaves", "leaf", "192c21", "496b36", "8ca85a", .88, .9),
    ("stone", "ashlar", "343432", "77766d", "a8a28f", .92, 2.4),
    ("wood", "plank", "302019", "785338", "b38556", .86, 2.0),
    ("roof", "shingle", "272a31", "5b6066", "838b8a", .92, 1.6),
    ("plaster", "plaster", "534436", "a09377", "d1c1a0", .96, 2.4),
    ("forest_ground", "forest", "252b20", "566142", "8d8665", .98, 3.0),
    ("ash_ground", "sand", "49372c", "947445", "cfaa74", .98, 3.0),
    ("frost_ground", "snow", "485662", "92a9b5", "d7e1df", .9, 3.0),
    ("citadel_ground", "paving", "2b2930", "595765", "97909d", .94, 3.0),
    ("abyss_ground", "basalt", "291f21", "49363a", "91604b", .94, 3.0),
    ("ash_stone", "ashlar", "49352a", "876b4c", "c29a65", .92, 2.4),
    ("frost_stone", "ashlar", "34464f", "728b91", "c0d2d1", .85, 2.4),
    ("citadel_stone", "ashlar", "292832", "656274", "948ba4", .9, 2.4),
    ("abyss_stone", "basalt", "211e25", "4b4048", "806052", .9, 2.4),
]


def color(s):
    return tuple(bytes.fromhex(s))


def mix(a, b, t):
    t = min(1, max(0, t))
    return tuple(round(x * (1-t) + y*t) for x, y in zip(a, b))


def smooth(t):
    return t*t*(3-2*t)


class Noise:
    def __init__(self, rng, nx, ny):
        self.nx, self.ny = nx, ny
        self.a = [[rng.random() for _ in range(nx)] for _ in range(ny)]

    def at(self, x, y):
        u, v = x*self.nx, y*self.ny
        i, j = math.floor(u), math.floor(v)
        t, s = smooth(u-i), smooth(v-j)
        a, b = self.a[j%self.ny], self.a[(j+1)%self.ny]
        return (a[i%self.nx]*(1-t)+a[(i+1)%self.nx]*t)*(1-s)+(b[i%self.nx]*(1-t)+b[(i+1)%self.nx]*t)*s


def dist(x):
    return abs((x+.5)%1-.5)


def chunk(tag, data):
    return struct.pack(">I", len(data)) + tag + data + struct.pack(">I", zlib.crc32(tag+data))


def png(rows, size=N):
    return b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR", struct.pack(">IIBBBBB", size, size, 8, 2, 0, 0, 0))+chunk(b"IDAT", zlib.compress(b"".join(b"\0"+row for row in rows), 9))+chunk(b"IEND", b"")


def generate(row, *, height_size=None):
    """Sample the same seeded motifs for paint or unlit, periodic relief."""
    size = N if height_size is None else height_size
    ident, motif, low, mid, high, roughness, metres = row
    seed = int.from_bytes(hashlib.sha256(("EDRAN-014D/"+ident).encode()).digest()[:8], "big")
    rng = random.Random(seed)
    broad, medium, fine, grain = [Noise(rng, i, i) for i in (4, 9, 24, 64)]
    fibers = Noise(rng, 48, 5)
    tile = Noise(rng, 8, 8)
    sites = [[(rng.uniform(.18,.82),rng.uniform(.18,.82),rng.random()) for _ in range(6)] for _ in range(6)]
    palette = [color(v) for v in (low, mid, high)]
    rows = []
    for j in range(size):
        y = j/(size-1) if height_size is None else j/size
        pixels = bytearray() if height_size is None else []
        for i in range(size):
            x = i/(size-1) if height_size is None else i/size
            b, m, f, g = broad.at(x,y), medium.at(x,y), fine.at(x,y), grain.at(x,y)
            t = .48+.25*(b-.5)+.17*(m-.5)+.17*(f-.5)+.13*(g-.5)
            if motif == "bark":
                u = x + .012*math.sin(2*math.pi*y) + .11*(b-.5)+.035*(m-.5)
                ridge = abs(math.sin(2*math.pi*(u*7+.16*math.sin(4*math.pi*y))))
                t += .32*ridge-.18 + .42*(fibers.at(u,y)-.5)
                t += .14*(fine.at(u*1.0,y)-.5)
                if ridge < .12: t -= .20
                if fibers.at(u,y)<.22: t -= .14
            elif motif == "plank":
                u = x*5
                knot = math.sin(2*math.pi*y*2)*.045
                grain_line = abs(math.sin(2*math.pi*(x*46+knot*8+.32*b)))
                t += .12*grain_line+.16*(fibers.at(x,y)-.5)
                if dist(u)<.025: t -= .36
                elif .025<=dist(u)<.075: t += .16
            elif motif in ("ashlar","paving","shingle"):
                nx, ny = (4, 4) if motif == "ashlar" else ((5,5) if motif=="paving" else (6,8))
                cy = (y%1)*ny
                rowi = math.floor(cy)
                cx = ((x%1)*nx+(.5 if rowi%2 else 0))%nx
                # even row count for stagger motif; paving uses straight grid.
                if motif=="paving": cx=(x%1)*nx
                xx, yy = cx%1,cy%1
                d = min(xx,1-xx,yy,1-yy)
                if motif=="shingle":
                    # Dark overlapping lip of each slate tile, weathered chamfer.
                    edge=.11*math.sin(math.pi*xx)
                    d=min(xx,1-xx,dist(yy-edge))
                vv=tile.at((math.floor(cx)%nx+.5)/nx,(rowi+.5)/ny)
                t += .27*(vv-.5)
                if d<.026: t=.11+.12*f
                elif d<.065: t += .16 if min(xx,yy)<.065 else -.16
                elif motif=="shingle": t += .24*(.5-yy)
            elif motif == "leaf":
                # Shingled silhouette and vein in dense painted leaf clusters, opaque.
                cy=((y+.027*(b-.5)+.018*(m-.5))%1)*10
                cx=(((x+.043*(m-.5))%1)*8+.5*(math.floor(cy)%2))%1
                yy=cy%1
                shape=((cx-.5)/(.51*math.sin(math.pi*yy)+.035))**2
                if shape>1: t-=.27
                else:
                    t+=.14*(1-shape)+.13*(.5-yy)
                    if abs(cx-.5)<.025 or abs(math.sin((abs(cx-.5)*1.1+yy)*math.pi*5))<.075: t+=.12
            elif motif == "forest":
                t += .25*(m-.5)+.18*(f-.5)
                if f>.71 and g>.54: t+=.17
                if m<.31: t-=.16
            elif motif == "sand":
                t += .1*math.sin(2*math.pi*(y*8+.7*math.sin(2*math.pi*x)+.25*b))
                if g>.68: t+=.12
            elif motif == "snow":
                t += .29*(b-.35) + .08*math.sin(2*math.pi*(y*5+.3*math.sin(2*math.pi*x)))
                if f<.27: t-=.14
            elif motif == "basalt":
                u=(x+.025*(m-.5))*6; v=(y+.023*(b-.5))*6
                ix,iy=math.floor(u),math.floor(v)
                nearest=[(100,0),(100,0)]
                for dy in (-1,0,1):
                    for dx in (-1,0,1):
                        a,c,h=sites[(iy+dy)%6][(ix+dx)%6]
                        d=(u-ix-dx-a)**2+(v-iy-dy-c)**2
                        if d<nearest[0][0]: nearest=[(d,h),nearest[0]]
                        elif d<nearest[1][0]: nearest[1]=(d,h)
                gap=math.sqrt(nearest[1][0])-math.sqrt(nearest[0][0])
                t+=.28*(nearest[0][1]-.5)+.15*min(1,gap)
                if gap<.04: t-=.26
                elif gap<.085: t+=.10
            elif motif == "plaster":
                t+=.20*(b-.5)
                if f<.27 and m<.4: t-=.14
            if height_size is not None:
                # Replace painted bevel highlights with symmetric heights.
                h = t
                if motif in ("ashlar", "paving", "shingle"):
                    h = .25*smooth(min(1,d/.08)) + .03*vv + .056*f + .036*g
                    if motif=="shingle":
                        h += .17*((yy-edge)%1)
                elif motif=="plank":
                    h = .29*smooth(min(1,dist(u)/.056)) + .10*fibers.at(x,y) + .04*grain_line
                elif motif=="leaf":
                    h = .29*max(0,1-shape) + .062*f + .036*g
                    if shape<=1 and abs(cx-.5)<.025: h += .046
                pixels.append(h)
                continue
            # Quantization preserves painterly texture and compresses well.
            t=round(min(1,max(0,t))*31)/31
            pixels.extend(mix(palette[0],palette[1],t*2) if t<=.5 else mix(palette[1],palette[2],(t-.5)*2))
        if height_size is not None:
            rows.append(pixels)
            continue
        # sample the periodic boundary exactly, avoiding rounding edge artifacts
        pixels[-3:]=pixels[:3]
        rows.append(bytes(pixels))
    if height_size is not None:
        return rows
    rows[-1]=rows[0]
    return png(rows), {
        "file": ident+".png", "motif": motif, "seedHex": f"{seed:016x}",
        "size":[N,N], "roughness":roughness, "tileMeters":metres,
        "fallback":"#"+mid, "palette":["#"+low,"#"+mid,"#"+high],
    }


def main():
    ROOT.mkdir(parents=True, exist_ok=True)
    manifest={"schema":1,"provenance":"D / Edran original procedural tile art; Python stdlib, no external resources","textures":{}}
    for row in ROWS:
        content, meta = generate(row)
        (ROOT/meta["file"]).write_bytes(content)
        meta["sha256"]=hashlib.sha256(content).hexdigest()
        meta["bytes"]=len(content)
        manifest["textures"][row[0]]=meta
    (ROOT/"manifest.json").write_text(json.dumps(manifest, indent=2, ensure_ascii=False)+"\n")


if __name__ == "__main__":
    main()
