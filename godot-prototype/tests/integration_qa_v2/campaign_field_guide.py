"""Independent reference for route lengths, families and card source data. No engine."""
from pathlib import Path
from collections import deque
import json, re
root=Path(__file__).resolve().parents[2]/'scripts'
def text(name): return (root/(name+'.gd')).read_text()
def data(name,key):
    source=text(name).split('const '+key,1)[1].split('=',1)[1].lstrip()
    return json.JSONDecoder().raw_decode(source)[0]
world='world_core/world_catalog'
creatures='encounter_core/creature_catalog'
guide='integration_c/campaign_field_guide'
world_names=data(world,'DISPLAY_NAMES')
assert len(world_names)==35 and len({v[0] for v in world_names.values()})==35
graph={z:set() for z in [*world_names,'town','i0','i1','i2','i3']}
def link(a,b):
    graph[a].add(b)
    graph[b].add(a)
for a in range(5):
    for x,y in [('f','c'),('f','h'),('f','l'),('f','r'),('c','m'),('h','s')]:
        link(x+str(a),y+str(a))
    link('town','f'+str(a))
    if a>0:link('f'+str(a-1),'f'+str(a))
for i in range(4):link('town','i'+str(i))
diameter=0
for origin in graph:
    depth={origin:0}
    q=deque([origin])
    while q:
        here=q.popleft()
        for neighbor in graph[here]-depth.keys():
            depth[neighbor]=depth[here]+1
            q.append(neighbor)
    assert set(depth)==graph.keys()
    diameter=max(diameter,max(depth.values()))
assert diameter==6
tips=data(guide,'TIPS')
families=data('encounter_ecology_v2/ecology_data','DATA')['families']
assert set(tips)==set(families) and len(set(tips.values()))==22
patterns={r[0]:r for r in data('encounter_core/attack_patterns','ROWS')}
shapes=data(guide,'DODGE')
for key,shape,warn,rest,reach,radius,_ in patterns.values():
    actual='disk' if shape in ('support','single') else shape
    assert actual in shapes and warn>0 and rest>0 and reach>0
bosses=data(creatures,'BOSSES')
ids=data('campaign_core/campaign_catalog','BOSSES')
palettes=data('region_core/region_catalog','PALETTES')
assert len(bosses)==len(ids)==len(palettes)==5
for a,boss in enumerate(bosses):
    assert ids[a]==palettes[a]+'-'+boss[0] and boss[4] in patterns
    assert 'l'+str(a) in graph['f'+str(a)]
watch=data('campaign_encounter_core/catalog','NAMES')
areas=0
for zone in world_names:
    field=data(creatures,'FIELD_ROSTERS')[int(zone[1])]
    roster=data(creatures,'CAVE_ROSTER') if zone[0] in 'cm' else data(creatures,'HOUSE_ROSTER') if zone[0] in 'hs' else field
    assert set(roster)<=tips.keys()
    if zone[1]=='0': assert set(roster)&watch.keys()
    areas+=1
assert len(watch)==15
assert 'World.list_neighbors(' in text(guide) and 'Attacks.spec(' in text(guide)
assert 'Elements.channel(' in text(guide) and 'Watch.list_for_zone(' in text(guide)
for module in (guide,'integration_c/campaign_guide_panel'):
    assert not re.search(r'\.record\(|\.claim\(|\.track\(|\.save\(|\.travel\(|_action\.call|FileAccess|func _process',text(module))
print(len(graph)**2,'reference paths, diameter',diameter,'gates,',areas,'regional rosters,',len(tips),'families,',len(watch),'watch names,',len(ids),'bosses')
