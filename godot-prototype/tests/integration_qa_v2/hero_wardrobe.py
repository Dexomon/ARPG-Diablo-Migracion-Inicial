"""Offline catalog/mesh coverage. Does not execute GDScript."""
from itertools import product
import json
from pathlib import Path
import re
import struct

root = Path(__file__).resolve().parents[2]
scripts = root / 'scripts'


def table(path, key):
    text = (scripts / path).read_text(encoding='utf8')
    suffix = re.split(r'const '+key+r'\s*:?=\s*', text, maxsplit=1)[1]
    return json.JSONDecoder().raw_decode(suffix)[0]


src = 'character/appearance.gd'
editor = 'character_lobby/appearance_editor.gd'
classes = table('character/class_catalog.gd', 'IDS')
styles, kits, parts, channels, slots = (table(src, k) for k in ('STYLES', 'EQUIPPED', 'SHAPES', 'CHANNELS', 'PREVIEW'))
labels = table(editor, 'PARTS')
assert set(classes) == set(styles) == set(kits) and len(classes) == 7
assert set(channels) == set(table(editor, 'LABELS')) and len(channels) == 9
assert set(slots) == set(table('items/catalog.gd', 'ARMOR'))
assert set(parts) == set(labels)
assert len(set(map(tuple,kits.values()))) == 7
for key, ids in parts.items():
    assert len(set(ids)) == len(labels[key])-1 == len(ids)
for palette in ['COMPLEXIONS', 'PALETTE']:
    choices = table(editor, palette)
    assert len(set(choices.values())) == 12
    assert all(re.fullmatch('[a-f0-9]{6}', v) for v in choices.values())

binary = (root / 'assets/edran_towns_c/wardrobe.glb').read_bytes()
length = struct.unpack_from('<I', binary, 12)[0]
doc = json.loads(binary[20:20+length])
payload = binary[28+length:]
uvs = {}
for node in doc['nodes']:
    if 'mesh' not in node:
        continue
    primitive = doc['meshes'][node['mesh']]['primitives'][0]
    uv = doc['accessors'][primitive['attributes']['TEXCOORD_0']]
    view = doc['bufferViews'][uv['bufferView']]
    assert uv['type'] == 'VEC2' and uv['componentType'] == 5126
    start = view['byteOffset']
    uvs[node['name']] = {int(u*16) for u,v in struct.iter_unpack('<ff',payload[start:start+view['byteLength']])}

base = projections = 0
for cls,p in styles.items():
    assert len(p) == 11 + len(channels)
    assert all(re.fullmatch('[a-f0-9]{6}', v) for v in p[11:])
    head,plate,sleeve,leg,greave,foot,charm = kits[cls]
    assert p[9] != charm
    initial = dict(zip(['face','haircut','build','top','lower','arm','leg','calf','shoe','accessory'],p[:10]))
    for key in parts:
        assert initial[key] in parts[key]
    for combination in product(*parts.values()):
        meshes = [("body" if field=="build" else field)+str(i) for field,i in zip(parts,combination)]
        assert all(m in uvs for m in meshes)
        base += 1
    for mask, show in product(range(1<<len(slots)), [True,False]):
        worn = {s for i,s in enumerate(slots) if mask & (1<<i)}
        idx = {'face':p[0], 'haircut':head if show and 'casco' in worn else p[1],
               'body':p[2], 'top':plate if 'pecho' in worn else p[3], 'lower':p[4],
               'arm':sleeve if 'pecho' in worn else p[5], 'wrist':2 if 'guantes' in worn else p[5],
               'leg':leg if 'botas' in worn else p[6], 'calf':greave if 'botas' in worn else p[7],
               'shoe':foot if 'botas' in worn else p[8], 'accessory':charm if 'amuleto' in worn else p[9]}
        colors = {k:uvs[k+str(v)] for k,v in idx.items()}
        assert {0,1} <= colors['face'] and 2 in colors['body'] and 3 in colors['leg'] and 12 in colors['shoe']
        if 'pecho' in worn:
            assert {10,15} <= colors['top']
        if 'guantes' in worn:
            assert {5,10} <= colors['wrist']
        if 'botas' in worn:
            assert colors['calf'] & {7,10,12}
        projections += 1

print(f'{base} combinaciones de rasgos y vestuario, {projections} proyecciones de equipo y casco, '
      f'{len(channels)} tintes y {len(classes)} clases con mallas y UV disponibles.')
