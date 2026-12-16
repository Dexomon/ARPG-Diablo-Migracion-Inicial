"""Offline asset and geometry checks. No Godot import required."""
from itertools import product
from pathlib import Path
import json
import math
import struct
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT/'tools/landscapes_c'))
from landmarks import OUT, asset


def literal(path, key):
    return json.JSONDecoder().raw_decode((ROOT/path).read_text().split('const '+key+' := ', 1)[1])[0]


def geometry(filename='landscapes.glb', builder=asset, inspect=None):
    glb = (OUT/filename).read_bytes()
    assert builder() == glb
    magic, version, size, n, chunk = struct.unpack_from('<4sIII4s', glb)
    assert (magic, version, size, chunk) == (b'glTF', 2, len(glb), b'JSON')
    meta = json.loads(glb[20:20+n])
    data = glb[n+28:]
    assert len(data) == meta['buffers'][0]['byteLength']

    def unpack(index):
        a = meta['accessors'][index]
        v = meta['bufferViews'][a['bufferView']]
        fmt = '<I' if a['type'] == 'SCALAR' else '<fff'
        start = v['byteOffset']
        rows = list(struct.iter_unpack(fmt, data[start:start+v['byteLength']]))
        assert len(rows) == a['count']
        return rows

    bounds, triangles = {}, 0
    for node in meta['nodes'][1:]:
        name = node['name']
        assert name not in bounds
        parts = meta['meshes'][node['mesh']]['primitives']
        assert len(parts) == 1
        part = parts[0]
        xyz, normals, colors = [unpack(part['attributes'][key]) for key in ('POSITION','NORMAL','COLOR_0')]
        indices = unpack(part['indices'])
        assert len(xyz) == len(normals) == len(colors)
        assert len(indices)%3 == 0 and max(indices)[0] < len(xyz)
        assert all(abs(math.hypot(*normal)-1) < 1e-5 for normal in normals)
        assert all(math.isfinite(c) for pt in xyz for c in pt)
        assert all(0 <= c <= 1 for rgb in colors for c in rgb)
        triangles += len(indices)//3
        bounds[name] = tuple(max(abs(c) for c in row) for row in zip(*xyz))
        if inspect is not None:
            inspect(name, xyz)
    print(f'GLB reproducible, {len(bounds)} modelos, {triangles} triángulos en la biblioteca')
    return bounds


def corridors(regions):
    # Verify the real route templates that feed the mask. This is independent
    # of the GDScript connector search, which has its own in-engine test.
    plans = literal('scripts/world_v2/layout/forest_data.gd','DATA')['zones']
    for act in ['ii','iii','iv','v']:
        plans.update(literal(f'scripts/world_v2/layout/acts_ii_v/act_{act}_data.gd','DATA'))
    assert set(plans) == set(regions)
    seeds = [0, 42, 4294967295]
    shelf_checks = []
    for zone, plan in plans.items():
        width, height = plan['size']
        for seed in seeds:
            def displacement(x, y):
                rank = 2166136261
                for b in f'{seed}|{zone}|{x}|{y}'.encode():
                    rank = ((rank ^ b)*16777619) & 0xffffffff
                return rank%3-1

            centers = []
            floor = set()
            for x,y,w,h in plan['rooms']:
                a,b = x+displacement(x,y), y+displacement(y,x)
                centers.append((a,b))
                floor.update(product(range(a-w//2,a-w//2+w),range(b-h//2,b-h//2+h)))
                # The public gate offset (+3,+3) is inside a room.
                assert w-w//2>3 and h-h//2>3
            # Each route digs horizontal then vertical. A one-cell shoulder
            # around a segment must fit entirely within the inner border.
            paint = set()
            for i,j in plan['links']:
                x,y = centers[i]
                u,v = centers[j]
                paint.update((k,y) for k in range(min(x,u),max(x,u)+1))
                paint.update((u,k) for k in range(min(y,v),max(y,v)+1))
            assert all(1 < x < width-2 and 1 < y < height-2 for x,y in paint)
            pending = [centers[0]]
            visited = set()
            while pending:
                x,y = pending.pop()
                if (x,y) in visited or (x,y) not in paint:
                    continue
                visited.add((x,y))
                pending.extend(((x-1,y),(x+1,y),(x,y-1),(x,y+1)))
            assert visited == paint and set(centers) <= visited, (zone,seed)
            if regions[zone]['actIndex'] > 0:
                # Necessary geometry, before live site/member reservations.
                # Require a lateral or north wall within four cells of a route.
                for x,y in paint:
                    floor.update(product(range(x-1,x+2),range(y-1,y+2)))
                gates = [(centers[i][0]+3,centers[i][1]+3) for i in plan['gateRooms'].values()]
                excluded = set()
                for x,y in gates+[centers[0]]:
                    excluded.update(product(range(x-3,x+4),range(y-3,y+4)))
                available = set()
                for x,y in paint:
                    for dx,dy in [(1,0),(-1,0),(0,-1)]:
                        for n in range(1,5):
                            cell = a,b = x+dx*n,y+dy*n
                            if cell in floor:
                                continue
                            if 0<a<width-1 and 0<b<height-1 and cell not in excluded:
                                available.add(cell)
                            break
                assert available, (zone,seed)
                shelf_checks.append(len(available))
    print(f'{len(plans)*len(seeds)} redes de sectores conectadas, semillas {seeds}')
    print(f'{len(shelf_checks)} trazados II–V con margen junto al camino antes de reservas locales')


def streets(plans):
    ids = literal('scripts/world_v2/hub_service_placements/service_references.gd', 'DATA')['serviceIds']
    # Local coordinates relative to hub_layout.gd. Every possible offset
    # simply translates this room and its corresponding service pads together.
    footprints = [set(), {(-4,5),(4,5)}, set()]
    for i, service in enumerate(ids):
        if service in ['herrero-equipment','mercader-shop','joyero-gems','tablon-quests','mapa-routes']:
            room, index = divmod(i, 3)
            x, y = -5+index*5, 9 if room == 1 else -9
            footprints[room].update(product(range(x-1,x+2),range(y-1,y+2)))
    traces = set()
    for key, routes in plans.items():
        trace = set()
        for line in routes:
            assert line[0] == [0,0]
            for (x,y), (u,v) in zip(line,line[1:]):
                assert (x == u) != (y == v)
                trace.update(product(range(min(x,u),max(x,u)+1), range(min(y,v),max(y,v)+1)))
        assert all(-9 <= x < 9 and -13 <= y < 13 for x,y in trace)
        for occupied in footprints:
            assert trace.isdisjoint(occupied), (key, trace & occupied)
        traces.add(frozenset(trace))
    assert len(traces) == 4
    print('4 trazados de calles distintos dentro de 12 sectores sin invadir los puestos')


if __name__ == '__main__':
    models = geometry()
    catalog = literal('scripts/world_v2/world_data.gd','DATA')
    districts, finish, air = [literal('scripts/landscapes_c/profiles.gd', key)
                              for key in ('DISTRICTS','FINISH','WEATHER')]
    plans = literal('scripts/landscapes_c/paths.gd','STREETS')
    assert set(plans) == set(catalog['hubs'])-{'hub/act-0'}
    assert set(districts) == set(catalog['regions']) | set(plans)
    assert len({districts[k][1] for k in catalog['regions'] if k.endswith('0')}) == 7
    assert len({districts[k][4] for k in catalog['regions'] if k.endswith('0')}) == 7
    used = set()
    for zone, (path, major, minor, small, tone, sky) in districts.items():
        assert path in range(6) and tone in finish and sky in air
        for part in [major,minor]:
            x, _, z = models[part]
            assert max(x,z)*1.04 < 2.65, part
        x, h, z = models[small]
        assert h*1.05 < .4 and math.hypot(x,z)*1.05+6*math.hypot(.21,.20) < 3, small
        used.update([major,minor,small])
        if zone in plans:
            frame = 'court'+zone[-1]
            x, _, z = models[frame]
            assert x < 3 and z+1.84 < 3
            used.add(frame)
    for part in literal('scripts/landscapes_c/landscape.gd','RIMS').values():
        x, _, z = models[part]
        assert x*1.08 < 3 and z*1.08+1.11 < 2.65, part
        used.add(part)
    assert set(models) == used
    print('35 regiones y 4 refugios. 7 hitos y 7 acabados distintos en el acto I')
    streets(plans)
    corridors(catalog['regions'])
