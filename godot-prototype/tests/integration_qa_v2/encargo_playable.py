"""Static consistency of hero lineage tables and mesh references. No Godot runtime."""
from itertools import product
import json
from pathlib import Path
import re
import struct

root = Path(__file__).resolve().parents[2]


def source(path):
    return (root / 'scripts' / (path+'.gd')).read_text(encoding='utf8')


def table(path, name):
    body = source(path).split('const '+name+' := ', 1)[1]
    return json.JSONDecoder().raw_decode(body)[0]


def meshes(path):
    data = (root / 'assets' / path).read_bytes()
    length, = struct.unpack_from('<I', data, 12)
    nodes = json.loads(data[20:20+length])['nodes']
    return {node['name'] for node in nodes if 'mesh' in node}


kin = meshes('edran_lineages_c/kin.glb')
kit = meshes('edran_towns_c/wardrobe.glb')
names = table('integration_c/encargo_lineages', 'LOOKS')
notes = table('integration_c/encargo_lineages', 'NOTES')
motion = table('integration_c/encargo_hero_motion', 'STYLE')
metrics = table('integration_c/encargo_affinities', 'METRICS')
proposals = table('integration_c/encargo_affinities', 'PROPOSALS')
gestures = table('character_lobby/appearance_editor', 'GESTURES')
looks = 'character/appearance'
classes, armor, slots = [table(looks, name) for name in ('STYLES','EQUIPPED','PREVIEW')]
assert len(names)==18 and names.keys()==notes.keys()==proposals.keys()
assert len(classes)==7 and classes.keys()==armor.keys()==table('hero_motion_c/takes','BASIC').keys()
assert set(motion)==set(names)-{'human'} and len(set(map(tuple,motion.values())))==17
assert all(len(row)==7 and row[-1] in (-1,1) and max(map(abs,row))<=12 for row in motion.values())
takes = source('hero_motion_c/takes').split('const TAKES := {')[1].split('\n}')[0]
assert set(gestures)==set(re.findall(r'"(\w+)":\[', takes)) | {'idle','walk','run','defeat'}
assert len(gestures)==17
assert {'vaelunPlain','durganPlain','vaelunHoof','drakhenTail','zarethTail','mavariTail'} <= kin
for key, row in proposals.items():
    if key=="human":
        assert row==[]
        continue
    assert len(row)==len(set(row))==6 and notes[key]
    for i, metric in enumerate(row):
        _, percent, sense = metrics[metric]
        assert sense==(-1 if metric in ('cost','sprint','recovery') else 1)
        assert 0<percent<=6
        delta = percent*sense*(1 if i<3 else -1)
        assert (delta*sense>0)==(i<3)
    assert key+'Head' in kin
    for ch in ('skin','hair'):
        assert len(names[key][ch])==2 and all(re.fullmatch('[0-9a-f]{6}',v) for v in names[key][ch])

count = 0
for cls,key,mask,helmet in product(classes,names,range(1<<len(slots)),[False,True]):
    p = classes[cls]
    head,plate,sleeve,leg,greave,foot,charm = armor[cls]
    worn = {slot for i,slot in enumerate(slots) if mask&(1<<i)}
    build = p[2] if key=='human' else names[key]['build']
    boots = 'botas' in worn
    chest = 'pecho' in worn
    accessory = charm if 'amuleto' in worn else p[9]
    if key+'Tail' in kin and accessory in (8,9):
        accessory = 4
    parts = dict(body=build,face=p[0] if key=='human' else 0,
                 haircut=head if helmet and 'casco' in worn else (p[1] if key=='human' else 0),
                 top=plate if chest else p[3],lower=p[4],arm=sleeve if chest else p[5],
                 wrist=2 if 'guantes' in worn else p[5],leg=leg if boots else p[6],
                 calf=greave if boots else p[7],shoe=foot if boots else p[8],accessory=accessory)
    assert {part+str(index) for part,index in parts.items()} <= kit, (cls,key,mask)
    count += 1
assert count==16128
print('126 class/lineage combinations,',count,'mesh projections, 17 gesture names, 102 proposals and a neutral human')
