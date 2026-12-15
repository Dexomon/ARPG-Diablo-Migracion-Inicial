"""Validate the shipped binary, NPC source coverage, dye layers and rig sockets."""
import json
import math
from pathlib import Path
import re
import struct
import sys

root = Path(__file__).resolve().parents[2]
sys.dont_write_bytecode = True
sys.path.insert(0,str(root/'tools/towns_c'))
import wardrobe

raw = wardrobe.OUT.read_bytes()
assert raw == wardrobe.build()
tag, version, size, length, chunk = struct.unpack_from('<4sIIII',raw)
assert tag==b'glTF' and version==2 and size==len(raw) and chunk==0x4e4f534a
doc=json.loads(raw[20:20+length])
assert raw[length+24:length+28]==b'BIN\0'
payload=raw[length+28:]
assert len(payload)==doc['buffers'][0]['byteLength']
assert len(doc['nodes'][0]['children'])==len(doc['meshes'])==61


def attr(idx):
    a=doc['accessors'][idx]
    v=doc['bufferViews'][a['bufferView']]
    offset=v['byteOffset']
    data=payload[offset:offset+v['byteLength']]
    rows=list(struct.iter_unpack('<'+'f'*int(a['type'][-1]),data))
    assert a['componentType']==5126 and a['count']==len(rows) and len(rows)%3==0
    assert all(math.isfinite(x) for row in rows for x in row)
    return rows


parts={}
for node in doc['nodes'][1:]:
    prim=doc['meshes'][node['mesh']]['primitives']
    assert len(prim)==1 and node['name'] not in parts
    p,n,uv=(attr(prim[0]['attributes'][k]) for k in ['POSITION','NORMAL','TEXCOORD_0'])
    assert len(p)==len(n)==len(uv)
    assert all(abs(math.hypot(*v)-1)<1e-5 for v in n)
    assert all(v==.5 and 0<u<1 and (u*16)%1==.5 for u,v in uv)
    parts[node['name']]=len(p)//3
    if node['name'].startswith('shoe'):
        assert abs(min(v[1] for v in p)+.12)<1e-6
roster=(root/'scripts/towns_c/roster.gd').read_text()
cast=json.loads(roster.split('const FIXED := ')[1].split('\nconst SKINS')[0])
catalog=json.loads((root/'assets/edran_npc_portraits_v2/manifest.json').read_text())
assert set(cast)==set(catalog['rows']) | {'training_keeper'}
assert len({tuple(p[:10]) for p in cast.values()})==len(cast)==22
slots=['face','haircut','body','top','lower','arm','leg','calf','shoe','accessory','wrist']
counts=[]
for key,p in cast.items():
    assert len(p)==16 and .88<=p[10]<=1.1
    assert all(re.fullmatch('[a-f0-9]{6}',s) for s in p[11:])
    if key in catalog['rows']:
        portrait=(root/'assets/edran_npc_portraits_v2'/catalog['rows'][key]['file']).read_text()
        assert p[11] in portrait
    counts.append(sum(parts[slot+str(index)]*(2 if slot in ('arm','wrist','leg','calf','shoe') else 1)
                      for slot,index in zip(slots,p[:10]+[p[5]])))
print(f'GLB {len(parts)} parts, {sum(parts.values())} triangles in kit. {len(cast)} different fixed profiles, {min(counts)}–{max(counts)} triangles per fixed character, 21 matches with portraits.')
