"""Offline checks for the authored data, generator and bank mask contract."""
import json
import math
from collections import Counter
from itertools import product

from landscapes import ROOT, geometry, literal
import encounter_list
import roadside


def records():
    names = literal('scripts/world_core/world_catalog.gd', 'DISPLAY_NAMES')
    zones = json.loads((ROOT/'scripts/world_v2/world_data.gd').read_text().split('const DATA :=')[1])['regions']
    stories = literal('scripts/roadside_c/events.gd', 'STORIES')
    verbs = literal('scripts/roadside_c/encounters.gd', 'VERBS')
    variants = literal('scripts/roadside_c/encounters.gd', 'MODELS')
    assert set(stories) == set(names) == set(zones) and len(names) == 35
    for key, rows in stories.items():
        assert names[key][0] == zones[key]['name']
        assert len(rows) == 3 and len({row[2] for row in rows}) == 3
        assert all(len(row) == 6 and all(v.strip() for v in row) for row in rows)
    entries = [row for group in stories.values() for row in group]
    assert len(entries) == 105
    for i in (0, 1, 3, 4, 5):
        assert len(set(row[i] for row in entries)) == len(entries), i
    actions = Counter(row[2] for row in entries)
    assert set(actions) == set(verbs) == set(variants) | {'guardia'}
    assert encounter_list.OUT.read_text(encoding='utf-8') == encounter_list.render()
    print('35 nombres V1/V2, 105 pedidos y desenlaces únicos, 7 acciones', dict(actions))
    models = geometry('roadside.glb', roadside.asset)
    required = {'stockade'+str(i) for i in range(5)} | {'inn', 'camp', 'shell'}
    assert all(max(models[k][0], models[k][2]) <= 2.85 for k in required)
    assert set(models) == required | {name for pair in variants.values() for name in pair if name}
    assert len(models) == 18
    pairs = literal("scripts/roadside_c/wayfarers.gd", "FIRES")
    news = literal("scripts/roadside_c/wayfarers.gd", "NEWS")
    speakers = [speaker for title, a, b in pairs for speaker in (a, b)]
    assert len({p[0] for p in pairs}) == len(pairs) == 4
    assert len(set(news)) == 5 and all(int(zone[-1]) < len(news) for zone in zones)
    assert all(len(row) == 4 and all(v.strip() for v in row) for row in speakers)
    assert all(len({row[i] for row in speakers}) == 8 for i in range(4))
    for tile in (6, 9):
        factor = min(tile / 6, 1.3)
        for model, offset, scale in [('camp', -1.45, .59), ('fire', 1.04, .68)]:
            x, _, z = models[model]
            assert max(abs(offset) + z * scale, x * scale) * factor < tile / 2
        assert 1.75 * factor + .5 < tile / 2 and 3.5 * factor > 2.5
    print("4 neutral pairs, 8 distinct conversations, 5 acts, tent and fire fit both tile sizes")


# At shared edges the two 8-bit masks can differ. Compare the distance
# formula to the geometrical distance to the union of the open cells.
OFFSETS = [(0,-1), (1,0), (0,1), (-1,0), (-1,-1), (1,-1), (1,1), (-1,1)]


def distance(mask, u, v):
    d = (v, 1-u, 1-v, u)
    return min([.5] + [d[i] for i in range(4) if mask & (1 << i)]
               + [math.hypot(d[i], d[i-1]) for i in range(4) if mask & (16 << i)])


def banks():
    cases = 0
    for mask in range(256):
        opened = [p for i,p in enumerate(OFFSETS) if mask & (1 << i)]
        for u, v in product([i/8 for i in range(9)], repeat=2):
            exact = min([.5] + [math.hypot(max(0, x-u, u-x-1), max(0, y-v, v-y-1))
                                for x,y in opened])
            assert math.isclose(distance(mask,u,v), exact)
            cases += 1
    seams = 0
    for dx, dy in [(1,0), (0,1)]:
        local = sorted((set(OFFSETS) | {(x+dx,y+dy) for x,y in OFFSETS}) - {(0,0),(dx,dy)})
        for pattern in range(1 << len(local)):
            cells = {p for i,p in enumerate(local) if pattern & (1 << i)}
            def bits(a,b):
                return sum(1 << i for i,(x,y) in enumerate(OFFSETS) if (a+x,b+y) in cells)
            a, b = bits(0,0), bits(dx,dy)
            for i in range(9):
                u, v = (1,i/8) if dx else (i/8,1)
                assert distance(a,u,v) == distance(b,u-dx,v-dy)
                seams += 1
    print('256 máscaras,', cases, 'vértices y', seams, 'pares de borde coherentes')


if __name__ == '__main__':
    records()
    banks()
