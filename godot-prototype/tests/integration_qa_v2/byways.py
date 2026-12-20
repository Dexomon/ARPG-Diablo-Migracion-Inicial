"""Offline review of route continuity, bit packing and Edran's room graphs."""
from collections import Counter
from itertools import product
from landscapes import ROOT, literal


def review():
    plans = literal('scripts/world_v2/layout/forest_data.gd','DATA')['zones']
    for act in ['ii','iii','iv','v']:
        plans.update(literal(f'scripts/world_v2/layout/acts_ii_v/act_{act}_data.gd','DATA'))
    world = literal('scripts/world_v2/world_data.gd','DATA')['regions']
    assert set(world) == set(plans) and len(plans) == 35
    for key, plan in plans.items():
        rooms = plan['rooms']
        graph = [set() for _ in rooms]
        for a,b in plan['links']:
            assert a != b and b not in graph[a]
            graph[a].add(b)
            graph[b].add(a)
        queue = [0]
        for i in queue:
            queue.extend(n for n in graph[i] if n not in queue)
        assert len(queue) == len(rooms)
        junctions = [i for i,links in enumerate(graph) if len(links) >= 3]
        gates = set(plan['gateRooms'].values())
        assert gates.issubset(queue)
        loops = len(plan['links']) - len(rooms) + 1
        dead = [i for i,links in enumerate(graph) if len(links)==1 and i not in gates]
        focus = 'Revisar retorno desde sala '+str(dead[0]) if dead else (
            'Distinguir puerta de ramal en sala '+str(min(gates.intersection(junctions)))
            if gates.intersection(junctions) else 'Comprobar lectura de vuelta sin mapa')
        yield [key,world[key]['name'],len(rooms),len(plan['links']),len(gates),len(junctions),loops,focus]


def radius(mask,x,y):
    # Independent distance to the closest marked half-segment.
    return min((abs(x) if y < 0 and mask&1 or y > 0 and mask&4 else (x*x+y*y)**0.5),
               (abs(y) if x < 0 and mask&8 or x > 0 and mask&2 else (x*x+y*y)**0.5))


if __name__ == '__main__':
    rows = list(review())
    for walls,side in product(range(16),repeat=2):
        g = (side<<4) | walls
        assert g & 15 == walls and g >> 4 == side
    for a,b in product(range(16),repeat=2):
        for t in range(-50,51):
            if a&2 and b&8:
                assert radius(a,.5,t/100)==radius(b,-.5,t/100)
            if a&4 and b&1:
                assert radius(a,t/100,.5)==radius(b,t/100,-.5)
    source = (ROOT/'scripts/roadside_c/encounters.gd').read_text().split('func meeting_places()')[1].split('func pins()')[0]
    assert 'goal' not in source and 'offer.home' in source and 'stop.home' in source
    print('35 connected plans, 256 masks, 12928 seam samples. Independent cycles',Counter(r[6] for r in rows))
    for row in rows:
        print('| '+' | '.join(map(str,row))+' |')
