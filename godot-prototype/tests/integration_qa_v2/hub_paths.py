"""Independent floor model for C's hub reservations. Does not execute Godot."""
from collections import deque
from itertools import product
from pathlib import Path
import json

ROOT = Path(__file__).resolve().parents[2]


def data(path):
    return json.loads((ROOT / path).read_text(encoding="utf-8").split("const DATA :=", 1)[1])


def square(x, y, r):
    return set(product(range(x-r, x+r+1), range(y-r, y+r+1)))


def check(ys, services, ids):
    # hub_layout.gd generates 18x26 rooms and corridors three cells wide.
    rooms = list(zip((12, 32, 52), ys))
    floor = set()
    for x, y in rooms:
        floor.update(product(range(x-9, x+9), range(y-13, y+13)))
    start = rooms[1]
    stone = (32, ys[1]-7)
    gates = [(x, y+6) for x, y in rooms[::2]]
    protected = square(*start, 3) | square(*stone, 2)
    for gate in gates:
        protected |= square(*gate, 3)
    for (x, y), (tx, ty) in zip(rooms, rooms[1:]):
        while True:
            corridor = square(x, y, 1)
            floor |= corridor
            protected |= corridor
            if x < tx:
                x += 1
            elif y != ty:
                y += 1 if ty > y else -1
            else:
                break
    blocked = set()
    contacts = set()
    for name in services:
        if name in ("cube", "stash"):
            x, y = (28 if name == "cube" else 36), ys[1]+5
            footprint = {(x, y)}
            contact = (x, y-1)
        else:
            sector, offset = divmod(ids.index(name), 3)
            cx, cy = rooms[sector]
            x, y = cx-5+5*offset, cy+(9 if sector == 1 else -9)
            footprint = square(x, y, 1)
            contact = (x, y+(-2 if sector == 1 else 2))
        assert footprint <= floor and not footprint & (protected | blocked)
        assert contact not in contacts
        blocked |= footprint
        contacts.add(contact)
    seen, queue = {start}, deque([start])
    while queue:
        x, y = queue.popleft()
        for p in ((x-1, y), (x+1, y), (x, y-1), (x, y+1)):
            if p in floor and p not in blocked and p not in seen:
                seen.add(p)
                queue.append(p)
    assert contacts.union(gates, [stone]) <= seen
    return len(contacts) + 3


if __name__ == "__main__":
    hubs = data("scripts/world_v2/world_data.gd")["hubs"]
    ids = data("scripts/world_v2/hub_service_placements/service_references.gd")["serviceIds"]
    assert len(hubs) == 5
    count = total = 0
    # All 27 geometric variants (including ones potentially unreachable by seed).
    for hub, ys, cube, trade in product(hubs, product(range(21, 24), repeat=3), (True, False), (True, False)):
        active = ["herrero-equipment", "joyero-gems", "mapa-routes", "tablon-quests"]
        if cube:
            active.append("cube")
        if trade:
            active.extend(("stash", "mercader-shop"))
        total += check(ys, active, ids)
        count += 1
    print(f"Modelo geométrico independiente: {count} casos, {total} destinos alcanzables")
