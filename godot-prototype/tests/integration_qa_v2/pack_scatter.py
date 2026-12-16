"""Independent numerical model for the bounded pack sampler. No Godot here."""
import math
from pathlib import Path
import re
from statistics import mean

ROOT = Path(__file__).resolve().parents[2]
source = (ROOT / 'scripts/expeditions_c/pack_scatter.gd').read_text()
limits = {k:float(v) for k,v in re.findall(r'const (\w+) := ([\d.]+)', source)}
R, M, GAP = limits["RADIUS"], limits["MARGIN"], limits["MIN_GAP"]
assert (R, M, GAP) == (10., .68, 1.02)
assert "RandomNumberGenerator" not in source and 'randf(' not in source
ONE = {(0,0)}
CROSS = ONE | {(0,1), (0,-1), (-1,0), (1,0)}
OPEN = {(x, y) for x in range(-1,2) for y in range(-1,2)}
ELBOW = {(0,0),(1,0),(1,1)}


def legal(p, cells, tile):
    x,y = p
    return all((math.floor((x+a)/tile+.5), math.floor((y+b)/tile+.5)) in cells
               for a in [-M,M] for b in [-M,M])


def sample(seed, key, count, tile, cells, blocked=(), reserve_only=False):
    state = 2166136261
    for b in f"{seed}/{key}/scatter".encode():
        state = ((state ^ b)*16777619) & 0xffffffff

    def unit():
        nonlocal state
        state = (state*1664525 + 1013904223) & 0xffffffff
        return state / 4294967296.

    def disk(radius):
        angle, length = unit()*math.tau, radius*math.sqrt(unit())
        return math.cos(angle)*length, math.sin(angle)*length

    inner = tile/2-M
    radius = R if len(cells)>1 else min(R,inner)
    spread = min(2.45,radius*1.48/math.sqrt(count))
    centers = [disk(radius*.52),disk(radius*.65)]
    pts = []
    for i in range(0 if reserve_only else count):
        for attempt in range(int(limits["ATTEMPTS"])):
            if attempt<4 and i%3:
                x,y = centers[i%2]
                a,b = disk(radius*.42)
                p = (x+a,y+b)
            elif attempt<40:
                p = disk(radius)
            else:
                p = (unit()*2-1)*inner,(unit()*2-1)*inner
            gap = max(GAP,spread*(1-min(1,attempt/22)*.57))
            if math.hypot(*p)>R or not legal(p,cells,tile): continue
            if any(math.dist(p,q)<gap for q in pts): continue
            if any(math.dist(p,q)<1.38 for q in blocked): continue
            pts.append(p)
            break
        else:
            break
    if len(pts)==count: return pts,False
    for retry in range(3 if reserve_only else 0,4):
        if retry==3 and not blocked: state=int(limits["RESERVE_SEED"])
        pts = []
        for i in range(count):
            best = -1
            for trial in range(64):
                p = (unit()*2-1)*inner,(unit()*2-1)*inner
                if any(math.dist(p,q)<1.38 for q in blocked): continue
                score = min([4.0]+[math.dist(p,q)**2 for q in pts])
                if score>=GAP*GAP and score>best: best,record = score,p
            if best<0: break
            pts.append(record)
        if len(pts)==count: return pts,True
    return [], True


def main():
    cases = reserve = 0
    starts = set()
    minimum = 100.
    maximum = 0.
    farthest = []
    for tile,small,large,cells in [(9,10,30,ONE),(6,5,14,ONE),(9,6,15,OPEN),
                                   (6,6,15,ELBOW),(9,10,30,CROSS),(6,6,15,CROSS)]:
        blocked = [(0.,0.),(1.5,-.3)] if len(cells)>1 else []
        for n in range(small,large+1):
            for seed in [0,42,4294967295,*range(1,33)]:
                key = f"pack-v2/f0/{n}"
                pts,compact = sample(seed,key,n,tile,cells,blocked)
                assert len(pts)==n, (tile,n,seed,cells)
                assert all(legal(p,cells,tile) for p in pts)
                assert all(math.dist(p,q)>=1.38 for p in pts for q in blocked)
                assert len({round(x,3) for x,y in pts})>=n*.75
                assert len({round(y,3) for x,y in pts})>=n*.75
                if seed==42: assert pts==sample(seed,key,n,tile,cells,blocked)[0]
                if cells==OPEN: starts.add(tuple(pts[0]))
                low = min(math.dist(p,q) for i,p in enumerate(pts) for q in pts[:i])
                high = max(math.hypot(*p) for p in pts)
                assert low>=GAP and high<=R
                if cells==OPEN: farthest.append(high)
                cases+=1
                reserve+=compact
                minimum = min(minimum,low)
                maximum = max(maximum,high)
    for n,tile in [(30,9),(15,6)]:
        points,_ = sample(0,"reserve",n,tile,ONE,reserve_only=True)
        assert len(points)==n and min(math.dist(a,b) for i,a in enumerate(points) for b in points[:i])>1.1
    assert len(starts)>300 and mean(farthest)>6
    assert not sample(42,"full",15,6,ONE,[(x,y) for x in range(-3,4) for y in range(-3,4)])[0]
    print(f"{cases} grupos modelados, {reserve} compactos, separación mínima {minimum:.4f} m, radio máximo {maximum:.4f} m, extremo medio en terreno abierto {mean(farthest):.2f} m.")


if __name__=="__main__":
    main()
