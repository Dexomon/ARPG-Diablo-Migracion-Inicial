"""Static data checks against the distributed rigs. No engine or asset writes."""
from pathlib import Path
import ast
import json
import math
import re
import sys

root = Path(__file__).resolve().parents[2]
assets = (Path(sys.argv[1]) if len(sys.argv) > 1 else root) / 'assets'
rig = (root/'scripts/hero_motion_c/rig.gd').read_text()
takes = (root/'scripts/hero_motion_c/takes.gd').read_text()


def literal(code, name):
    value = code.split('const '+name+' := ',1)[1].split('\nconst ',1)[0].split('\nstatic func',1)[0]
    return ast.literal_eval(value.strip().split('\nvar ',1)[0])


keys = literal(takes,'TAKES')
basic = literal(takes,'BASIC')
skills = literal(takes,'SKILLS')
assert set(basic.values()) <= keys.keys() and skills.keys() <= keys.keys()
assert len(set(basic.values())) == len(basic) == 7
n = 0
for name, rows in keys.items():
    t = 0
    for row in rows:
        assert len(row) == 15 and all(map(math.isfinite,row)), name
        assert t < row[0] < 1 and abs(row[-1]) < .2
        assert all(0 <= row[i] <= 120 for i in [5,8,11,13])
        assert all(abs(a)<160 for a in row[1:-1])
        t = row[0]
        n += 1
    if name in basic.values():
        assert min(abs(r[0] - (1-.65/1.2)) for r in rows) < 1e-6
catalog = json.loads((root/'scripts/skill_core/catalog.json').read_text())
kinds = [r['skill']['legacyParams'].get('mx', r['skill']['type']) for cls in catalog.values() for r in cls['skills']]
assert len(kinds) == 140 and set(kinds) <= set(sum(skills.values(),[])),set(kinds)-set(sum(skills.values(),[]))
assert len(literal(rig,'JOINTS')) == len(literal(rig,'BONES')) == 12
for cls in basic:
    if cls == 'guerrero':
        data=(assets/'models/warrior_reference.glb').read_bytes()
        obj=json.loads(data[20:20+int.from_bytes(data[12:16],'little')])
        joints = {obj['nodes'][idx]['name'] for skin in obj['skins'] for idx in skin['joints']}
        assert set(literal(rig,'BONES')+['pelvis']) <= joints
    else:
        key = cls.replace('í','i')
        obj=json.loads((assets/f'edran_creatures/class-{key}.gltf').read_text())
        nodes={node['name']:node for node in obj['nodes']}
        assert nodes['character-'+key]['scale'][1] == 1/16
        assert set(literal(rig,'JOINTS')+['rig-'+key]) <= nodes.keys()
        for side in 'LR':
            for parent,child in [('leg','shin'),('shin','foot'),('arm','forearm'),('forearm','hand')]:
                assert child+side in [obj['nodes'][i]['name'] for i in nodes[parent+side]['children']]
print(f'7 rig mappings, 12 joints + height per rig, {len(keys)} actions, {n} keys, 7 basic contact phases, {len(kinds)} skill records ({len(set(kinds))} kinds).')
