"""Static population, references and clearance. No engine or saved profiles."""
from pathlib import Path
from collections import Counter
from math import sin, cos, radians, dist, hypot
import json, re

root = Path(__file__).resolve().parents[2]
def table(file, name):
    data=(root/'scripts/integration_c'/('encargo_'+file+'.gd')).read_text()
    return json.JSONDecoder().raw_decode(data.split('const '+name+' := ')[1])[0]

plans=table('settlements','PLACES')
works=table('districts','WORKS')
cast=table('lineages','CAST')
looks=table('lineages','LOOKS')
assert plans.keys()==cast.keys()==works.keys() and len(works)==25
assert len({r['name'] for r in works.values()})==len({r['line'] for r in works.values()})==25
assert {r['key'] for r in works.values()}|{cast['r2'][0]}==set(looks)
assert len({r['craft'] for r in works.values()})==6
names=set()
for zone,plan in plans.items():
    w=works[zone]
    for label in [v[0] for v in plan['locals']]+[w['person']]:
        name=label.split(',')[0].casefold()
        assert name not in names, name
        names.add(name)
    pool=cast[zone][3]
    assert set(pool)<=set(looks) and 'tharun' not in pool
    count=len(plan['homes'])+7-(zone=='r2')
    street=Counter(pool[(i+ord(zone[0]))%len(pool)] for i in range(count))
    assert set(street)==set(pool)
    for k,key in [('h0','human'),('c1','avarim'),('c2','nethren'),('m2','durgan')]:
        if k==zone: assert street[key]>count/2,(zone,street)
    for k,pair in [('c0',('lethari','avarim')),('m1',('khorai','lethari')),('h2',('orvel','nethren'))]:
        if k==zone: assert set(pair)=={x for x,_ in street.most_common(2)},street
    x,z=plan['center']
    a=radians(w['angle'])
    def point(r,t=0):
        return (x+sin(a)*r+cos(a)*t,z+cos(a)*r-sin(a)*t)
    # Check the actual rotated footprints including the access lane and both paths.
    for radius,offset in [(r/10,0) for r in range(60,81)]+[(r/10,t) for r in range(63,77) for t in (-1.6,1.6)]+[(9.25,t/10) for t in range(-14,15)]:
        px,pz=point(radius,offset)
        assert dist((px,pz),(0,19))>3
        if zone=='r2': assert dist((px,pz),(x-.5,z-7.5))>3
        for i,(cx,cz) in enumerate([plan['church']]+plan['homes']):
            length=hypot(x-cx,z-cz)
            sx,sz=(x-cx)/length,(z-cz)/length
            dx,dz=px-cx,pz-cz
            width,depth=(3,3) if i==0 else (2.2+(i%3)*.21,2)
            assert abs(dx*sz-dz*sx)>width+.42 or abs(dx*sx+dz*sz)>depth+.42, (zone,i,radius,offset)
assert len(names)==100
lore=root.parent/'docs/world'
if lore.exists():
    docs={p:p.read_text() for p in lore.rglob('*.md')}
    towns=(lore/'03-pueblos-y-ciudades.md').read_text()
    assert len(re.findall(r'^\| AS-\d{3} ',towns,re.M))==38
    assert all(any(ref in t for t in docs.values()) for p in plans.values() for ref in p['threads'])
    print(len(docs),'lore documents indexed, 38 settlements')
print('25 workyards, 100 unique contacts, 18 lineages, 6 crafts')
