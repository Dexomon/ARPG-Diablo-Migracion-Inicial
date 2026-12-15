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
# Include the extra residential loops, the half-width of each group and
# the largest sidestep (.42 m) plus the personal radius (.38 m).
plan=(root/'scripts/towns_c/quarter_plan.gd').read_text()
solids=json.JSONDecoder().raw_decode(plan.split('const TOWN := ')[1])[0]['solids']
quarters=json.JSONDecoder().raw_decode(streets.split('const QUARTERS := ')[1])[0]
assert len(old)==5 and sum(r[0] for r in old)==9 and sum(r[0] for r in quarters)==10
count=0
for n,line in enumerate(old+quarters):
    space=(0,.74,.93)[line[0]-1]+.80
    for x,z in points(line):
        count+=1
        for cx,cz,w,d,h in solids:
            dist=math.hypot(max(0,abs(x-cx)-w/2),max(0,abs(z-cz)-d/2))
            assert dist>space,(n,x,z,space,dist,(cx,cz))
print(f'{count} samples across {len(old)+len(quarters)} refuge routes, 19 residents clear of physical obstacles.')
