"""Rebuild just the room floor in Python. No game execution or collision claims."""
from collections import deque
from itertools import product
from pathlib import Path
import re

root = Path(__file__).resolve().parents[2]
catalog = (root/"scripts/dungeons/dungeon_catalog.gd").read_text(encoding="utf-8")
specs = re.findall(r'"roomCount": (\d+), "minRoomSize": (\d+), "maxRoomSize": (\d+)', catalog)
assert len(specs) == 3


def room_floor(spec, seed):
    n, small, large = map(int,spec)
    stride = large + 4

    def between(low, high):
        nonlocal seed
        seed = (1664525*seed+1013904223) & 0xffffffff
        return low + ((seed*(high-low+1)) >> 32)

    floor = set()
    centers = []
    for i in range(n):
        gy, gx = divmod(i,3)
        if gy % 2:
            gx = 2-gx
        w,h = between(small,large),between(small,large)
        x = 1 + gx*stride + between(1,stride-w-1)
        y = 1 + gy*stride + between(1,stride-h-1)
        floor.update(product(range(x,x+w),range(y,y+h)))
        centers.append((x+w//2,y+h//2))
    for a,b in zip(centers,centers[1:]):
        bend = (b[0],a[1]) if between(0,1)==0 else (a[0],b[1])
        for u,v in [(a,bend),(bend,b)]:
            floor.update(product(*(range(min(l,r),max(l,r)+1) for l,r in zip(u,v))))
    return floor,centers[0],centers[-1]


def verify(floor,goal):
    distances = {goal:0}
    work = deque([goal])
    while work:
        x,y = work.popleft()
        for cell in [(x-1,y),(x+1,y),(x,y-1),(x,y+1)]:
            if cell in floor and cell not in distances:
                distances[cell] = distances[(x,y)]+1
                work.append(cell)
    assert distances.keys() == floor
    return distances


layouts = reachable = 0
for spec,seed in product(specs, [*range(100),4294967295]):
    tiles,start,end = room_floor(spec,seed)
    outward, back = verify(tiles,end),verify(tiles,start)
    assert outward[start] == back[end] > 0
    layouts += 1
    reachable += len(outward) + len(back)
print(f"Modelo de salas: {layouts} mapas, {reachable} pares celda/destino alcanzables")
