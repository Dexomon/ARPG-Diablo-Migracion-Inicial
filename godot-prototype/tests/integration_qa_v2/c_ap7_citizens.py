"""Run the AP2/5/6 checks first, then verify the shipped civil wardrobe and casting."""
from itertools import product
import importlib.util
from c_ap2_meshes import root, catalog, meshes, wardrobe, assets, kin, lineages

spec = importlib.util.spec_from_file_location('civil', root/'tools/towns_c/civilian_attire.py')
civil = importlib.util.module_from_spec(spec)
spec.loader.exec_module(civil)
assert civil.build() == civil.OUT.read_bytes()
bank = meshes(civil.OUT)
assert len(bank) == 15 and not bank.keys() & (assets.keys() | wardrobe.keys() | kin.keys())
all_parts = {**bank, **assets, **wardrobe, **kin}
base = 'scripts/towns_c/civilian_kit.gd'
fixed = catalog('scripts/towns_c/roster.gd','FIXED')
women = catalog(base,'FIXED_F')
assert len(fixed)==22 and set(women)=={'NPC-001','NPC-003','NPC-005','NPC-008','NPC-022'}
plans = catalog('scripts/integration_c/encargo_settlements.gd','PLACES')
districts = catalog('scripts/integration_c/encargo_districts.gd','WORKS')
cast = catalog('scripts/integration_c/encargo_lineages.gd','CAST')
locals_by_zone = catalog(base,'LOCALS')
assert set(locals_by_zone)==set(plans)==set(districts)==set(cast) and len(plans)==25
speakers = {}
for zone, models in locals_by_zone.items():
    assert len(models)==4 and set(models)=={'m','f'}
    names=[r[0] for r in plans[zone]['locals']]+[districts[zone]['person']]
    for i,(name,model) in enumerate(zip(names,models)):
        assert name not in speakers
        speakers[name]=model
        key=cast[zone][i] if i<3 else districts[zone]['key']
        assert key in lineages
        assert key+'Face0' in assets
assert len(speakers)==100
assert speakers['Lina, aguadora']=='f' and speakers['Garo, aparejador']=='m'
assert speakers['Brin, maestra de juntas']=='f' and speakers['Sael, afinador']=='m'
stories=catalog('scripts/roadside_c/events.gd','STORIES')
fires=catalog('scripts/roadside_c/wayfarers.gd','FIRES')
roles=[r[1] for rows in stories.values() for r in rows]
assert len(roles)==105
roles.extend(row[0] for pair in fires for row in pair[1:])
road=catalog('scripts/roadside_c/encounters.gd','WOMEN')
assert len(roles)==113 and len(set(road))==len(road) and set(road)<=set(roles)
assert all(pair[1][0] in road and pair[2][0] not in road for pair in fires)
for key in lineages:
    for face in range(6 if key=='human' else 2):
        assert key+'Face'+str(face) in assets
    if key!='human': assert key+'Head' in kin
for family,n in [('cut',4),('tunic',3),('haircut',10),('wrist',4),('leg',3),('calf',4),('shoe',4)]:
    assert all(family+str(i) in all_parts for i in range(n))
for i in range(4):
    assert abs(min(p[1] for p in bank['civilArm'+str(i)][1])+.315)<1e-6
for i in range(7):
    assert bank['civilTop'+str(i)][1]!=wardrobe['top'+str(i)][1]
count=0
for key,sex,top,lower,arm,detail in product(lineages,'mf',range(7),range(6),range(4),range(10)):
    face = key+'Face0' if sex=='f' else ('face0' if key=='human' else key+'Head')
    accessory = 4 if key+'Tail' in kin and detail in (8,9) else detail
    if sex=='f':
        parts=['civilTop'+str(top), 'civilArm'+str(arm),
               ('civilLower' if lower in (2,3) else 'hem')+str(lower),
               ('civilDetail' if accessory in (6,9) else 'detail')+str(accessory)]
    else:
        parts=['top'+str(top),'arm'+str(arm),'lower'+str(lower),'accessory'+str(accessory)]
    parts.extend([face, 'vaelunHoof' if key=='vaelun' else 'shoe0'])
    if key in ('zareth','drakhen','mavari'): parts.append(key+'Tail')
    if key=='tharun': parts.append('tharunRod')
    assert all(part in all_parts for part in parts)
    count+=1
assert count==60480
print('AP7:',len(bank),'meshes,',sum(x[0] for x in bank.values()),'triangles,',count,'outfit references')
print('Village models:',list(speakers.values()).count('f'),'female,',list(speakers.values()).count('m'),'male. Road roles:',len(roles))
