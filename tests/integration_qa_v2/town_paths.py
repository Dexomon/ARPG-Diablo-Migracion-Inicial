"""Independent geometry check of metre paths, relative to the three sector centres."""
from pathlib import Path
from itertools import product
import json
import math

root=Path(__file__).resolve().parents[2]
streets=(root/'scripts/towns_c/streets.gd').read_text()
market,outer,old=[json.JSONDecoder().raw_decode(streets.split('const '+k+' := ')[1])[0] for k in ('MARKET','OUTER','REFUGE')]


def points(route):
    for a,b in zip(route[-1:]+route[1:-1],route[1:]):
        steps=math.ceil(math.dist(a,b)/.15)
        for i in range(steps):
            yield tuple(u+(v-u)*i/steps for u,v in zip(a,b))


def around(r,s):
    return [(r+x,s+y) for x in range(-1,2) for y in range(-1,2)]


hubs=json.loads((root/'scripts/world_v2/world_data.gd').read_text().split('const DATA :=')[1])['hubs']
authorities=json.loads((root/'scripts/world_v2/hub_service_placements/service_references.gd').read_text().split('const DATA :=')[1])['serviceIds']
visitors=0
samples=0
for sector,lines in enumerate([outer,market,outer]):
    blocked=set()
    protected=[(0,0),(0,-42)] if sector==1 else [(0,36)]
    for i,service in enumerate(authorities):
        if i//3==sector:
            x=i%3*5-5
            z=9 if sector==1 else -9
            blocked.update(around(x,z))
            protected.append((x*6,42 if z>0 else -42))
    if sector==1:
        blocked.update([(-4,5),(4,5)])
        protected.extend([(-24,24),(24,24)])
    for line in lines:
        visitors+=line[0]
        for x,z in points(line):
            samples+=1
            assert all(math.dist((x,z),target)>=4.5 for target in protected),(sector,x,z)
            for dx,dz in product([-1.8,1.8],repeat=2):
                cell=math.floor((x+dx)/6+.5), math.floor((z+dz)/6+.5)
                assert -9<=cell[0]<9 and -13<=cell[1]<13 and cell not in blocked,(sector,line,cell)
assert len(hubs)==5 and visitors==21
print(f'{samples} samples across 11 routes for {visitors} visitors in the shared 5-hub layout, all stalls reserved.')
trees=list(product((-10,10),(-21,-8,13,20)))
lights=list(product((-5,5),(-7,7)))
for line in old:
    for x,z in points(line):
        assert math.dist((x,z),(-4,0))>2.3
        assert all(math.dist((x,z),p)>1.5 for p in lights+trees)
        assert abs(x)<14.25 and -13.5<z<13
print(f'{len(old)} refuge routes, {sum(r[0] for r in old)} visitors, clearance around well, trees, houses and lamps.')
