"""Cross-check active family contracts and independently bound the open-field curves."""
from pathlib import Path
from math import cos, isfinite
from itertools import product
import json, re
root=Path(__file__).resolve().parents[2]/'scripts'
def table(script, key):
    return json.JSONDecoder().raw_decode((root/script).read_text().split('const '+key+' := ')[1])[0]
ecology=table('encounter_ecology_v2/ecology_data.gd','DATA')
profiles=table('encounter_ecology_v2/behavior_profiles/behavior_data.gd','DATA')
shapes=table('integration_c/c114_pack_tactics.gd','SHAPES')
families=ecology['families']
assert len(shapes)==7 and len(families)==len(profiles)==22
catalog=(root/'encounter_core/creature_catalog.gd').read_text()
for family,row in families.items():
    record=next(line for line in catalog.splitlines() if line.strip().startswith('"'+family+'":'))
    assert row['role'] in record and row['patternId'] in record
    assert row['formationRole'] in shapes and family in profiles
angles=set()
count=0
for v in ecology['variants'].values():
    assert v['creatureId'].split('-')[1]==v['familyKey']
    family=families[v['familyKey']]
    assert all(family[k]==v[k] for k in ('role','patternId','formationRole'))
    role=v['formationRole']
    arc,span,minimum=shapes[role]
    assert 0<=minimum<=1 and 0<arc<1 and span>0
    for slot,rank,gap,lateral in product(range(40),('normal','élite','leader'),(.15,.35,1,3,6,24),(-100,0,100)):
        side=(-1,1)[slot%2]
        lane=(slot//2%4)/3
        angle=arc*(minimum+(1-minimum)*lane)
        if rank=='leader': angle*=.35
        elif rank=='élite': angle=min(.88,angle+.12)
        bend=side*angle
        if role=='perseguidor': bend=min(.75,max(-.75,bend*.55+lateral*.075))
        factor=min(1,max(0,(gap-.35)/span))
        theta=bend*factor
        assert isfinite(theta) and cos(theta)>.63
        if gap<=.35: assert theta==0
        if lateral==0 and gap==24: angles.add(round(theta,4))
        count+=1
assert len(angles)>=20
policy=(root/'integration_c/c114_pack_tactics.gd').read_text()
assert not re.search(r'get_nodes_in_group|rand[if]\(|move_and_slide|global_position\s*=|receive_hit|\.damage',policy)
enemy=(root/'enemy.gd').read_text()
assert '_pack_tactics.approach(' in enemy and '_pack_tactics.after_attack(' in enemy
assert 'not has_meta("campaign_elite_id")' in enemy
assert enemy.index('pursuit = path_provider.call')<enemy.index('pursuit = _open_approach')
print(len(families),'families',len(ecology['variants']),'regional variants',len(angles),'initial angles',count,'projected cases')
