"""Independent walkability of the 25 settlement plans, at 0.5 m resolution."""
import json,math
from pathlib import Path
root=Path(__file__).resolve().parents[2]
source=(root/'scripts/integration_c/encargo_villages.gd').read_text()
catalog=(root/'scripts/integration_c/encargo_settlements.gd').read_text()
crafts=(root/'scripts/integration_c/encargo_crafts.gd').read_text()
arena=(root/'scripts/arena.gd').read_text()
plans=json.loads(catalog.split('const PLACES := ')[1])
assert set(plans)=={k+str(i) for k in 'fhcrm' for i in range(5)}
assert all(len(set(row[k] for row in plans.values()))==25 for k in ('name','square','landmark','memory'))
assert len(set(str(row['homes']) for row in plans.values()))==25
assert 'and _road_safe()' in arena and 'not _near_village() or not _road_safe()' in arena
assert 'region_journey.zone() in ["f0","f1","f2","f3","f4"] and _road_safe()' in arena
assert 'Village.PLACES.has(region_layout.zoneId)' in arena
assert 'else preparation.arrival' in arena and 'and region_view.nearby(player).is_empty()' in arena
assert '_interact()\n\t\tif is_instance_valid(_village):' in arena
world=(root/'scripts/world_core/world_catalog.gd').read_text()
assert all('"'+k+'": [' in world for k in plans)
# Optional on a source checkout. The published distribution omits the design bible.
lore=root.parent/'docs/world'
if (lore/'README.md').exists():
    sources='\n'.join(path.read_text() for path in lore.rglob('*.md'))
    assert all(ref in sources for row in plans.values() for ref in row['threads'])
assert 'func history()' in source and 'func roads()' in source
names=set()
lines=set()
total=0
for zone,plan in plans.items():
    act=int(zone[-1])
    assert len(plan['colors'])==4 and all(len(c)==6 and int(c,16)>0 for c in plan['colors'])
    assert plan['threads'] and all(t.startswith(('AS-','REG-','PAC-','DIM-')) for t in plan['threads'])
    assert '"'+plan['landmark']+'":' in (source if zone.startswith('f') else crafts)
    assert plan['memory'].startswith(['Lúvara','Neral','Montes del Umbral','Frontera central','Límite de la Hondura'][act])
    total+=len(plan['homes'])
    px,pz=plan['center']
    blocks=[(px,pz,1.,0.,1.35,1.35)]
    doors=[]
    def open_at(p):
        x,z=p
        for a,b,s,c,w,d in blocks:
            if abs((x-a)*s+(z-b)*c)<d+.4 and abs((x-a)*c-(z-b)*s)<w+.4:
                return False
        return True
    for i,(x,z) in enumerate(plan['homes']+[plan['church']]):
        church=i==len(plan['homes'])
        d=3 if church else 2
        w=3 if church else 2.2+(i+1)%3*.21
        r=math.hypot(px-x,pz-z)
        dx,dz=(px-x)/r,(pz-z)/r
        blocks.append((x,z,dx,dz,w,d))
        doors.append((x+(d+1)*dx,z+(d+1)*dz))
    assert open_at((0,16))
    for i,(x,z) in enumerate(plan['homes']):
        r=math.hypot(x-px,z-pz)
        for k in range(51):
            distance=4.4+(r-2.95-4.4)*k/50
            assert open_at((px+(x-px)*distance/r,pz+(z-pz)*distance/r)),(zone,i,'street')
    for i in range(120):
        a=math.tau*i/120
        assert open_at((px+5.3*math.sin(a),pz+5.3*math.cos(a))),(zone,'ring')
    queue=[(0,16)]
    seen=set(queue)
    for x,z in queue:
        for u,v in [(x-.5,z),(x+.5,z),(x,z-.5),(x,z+.5)]:
            if max(abs(u),abs(v))<=20.5 and (u,v) not in seen and open_at((u,v)):
                seen.add((u,v))
                queue.append((u,v))
    for i in range(3):
        a=math.tau*i/3+act*.47
        if zone=='r2' and i==0:
            assert 'SURVEYOR_OFFSET := Vector3(-.5,0,-7.5)' in source
            assert math.hypot(.5,7.5)-5.3>2
            doors.append((px-.5,pz-7.5))
        else:
            doors.append((px+3.42*math.sin(a),pz+3.42*math.cos(a)))
    assert len(plan['locals'])==3
    names.update(row[0] for row in plan['locals'])
    assert all(open_at((i*.25,19)) for i in range(21)),(zone,"transit side road")
    for goal in doors+[(0,19),(5,19)]:
        assert min(math.dist(goal,p) for p in seen)<.5,(plan['name'],goal)
    print(plan['name'],len(plan['homes']),'homes, church and plaza reachable;',len(seen),'samples')
    lines.update(row[1] for row in plan['locals'])
assert len(names)==len(lines)==75
print(len(plans),'villages,',total,'homes,',len(names),'contacts')
