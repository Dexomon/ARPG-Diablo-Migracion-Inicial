"""Offline checks on the shipped town casting, lore references and actual GLB buffers."""
import json
import math
from pathlib import Path
import re
import struct
import sys

ROOT = Path(__file__).resolve().parents[2]
C = ROOT/'scripts/integration_c'
source = (C/'encargo_lineages.gd').read_text()
looks, cast = [json.JSONDecoder().raw_decode(source.split('const '+key+' := ')[1])[0]
               for key in ('LOOKS','CAST')]
plans = json.loads((C/'encargo_settlements.gd').read_text().split('const PLACES := ')[1])
notes = json.JSONDecoder().raw_decode(source.split('const NOTES := ')[1])[0]
assert set(notes)==set(looks) and len(set(notes.values()))==18
assert set(cast)==set(plans) and len(cast)==25
assert len(looks)==len({r['name'] for r in looks.values()})==18
residents = {}
for zone, (a,b,c,street) in cast.items():
    assert street and 'tharun' not in street
    assert all(k in looks for k in street)
    for index,key in enumerate([a,b,c]):
        resident_id = f"village/{zone[1] if zone.startswith('f') else zone}/{index}"
        assert resident_id not in residents
        residents[resident_id] = key
assert len(residents)==75 and set(residents.values())==set(looks)
assert [r for r,v in residents.items() if v=='tharun']==['village/r2/0']
assert len({p['name'] for p in plans.values()})==25
assert plans['r0']['name']=='Junco de Lúvara' and plans['r2']['name']=='Paso del Doble Arco'

lore = ROOT.parent/'docs/world'
if (lore/'README.md').is_file():
    texts = {p.name:p.read_text() for p in lore.rglob('*.md')}
    catalog = texts['04-razas.md']
    for i,look in enumerate(looks.values(),1):
        assert '| RAZ-%03d | %s' % (i,look['name']) in catalog
    towns = re.findall(r'^\| AS-\d{3} ([^|]+) \|',texts['03-pueblos-y-ciudades.md'],re.M)
    official = {s.split(' (')[0].strip().casefold() for s in towns}
    assert len(official)==38
    for plan in plans.values():
        assert plan['name'].casefold() not in official
        assert all(any(ref in body for body in texts.values()) for ref in plan['threads'])
    print(len(texts),'lore documents indexed,',len(official),'AS records, 18 lineage labels matched')

binary = (ROOT/'assets/edran_lineages_c/kin.glb').read_bytes()
magic,version,size,desc,kind = struct.unpack_from('<4sIII4s',binary)
assert (magic,version,size,kind)==(b'glTF',2,len(binary),b'JSON')
doc = json.loads(binary[20:20+desc])
length,kind = struct.unpack_from('<I4s',binary,20+desc)
payload = binary[28+desc:]
assert kind==b'BIN\0' and len(payload)==length

def values(i,dim):
    a = doc['accessors'][i]
    v = doc['bufferViews'][a['bufferView']]
    assert a['componentType']==5126 and a['type']==f'VEC{dim}'
    start = v['byteOffset']
    assert start+v['byteLength']<=length and v['byteLength']==dim*4*a['count']
    return list(struct.iter_unpack('<'+'f'*dim,payload[start:start+v['byteLength']]))

expected = {k+'Head' for k in looks if k!='human'}
expected.update(k+'Mantle' for k in ['nethren','kireth','khorai','elyndar','drakhen','demares','avarim'])
expected.update(['vaelunPlain','durganPlain','tharunRod','vaelunHoof','drakhenTail','mavariTail','zarethTail'])
assert len(doc['meshes'])==len(expected)==31
assert {row['name'] for row in doc['nodes'] if 'mesh' in row}==expected
triangles = 0
heads = {}
for mesh in doc['meshes']:
    attr = mesh['primitives'][0]['attributes']
    pts = values(attr['POSITION'],3)
    normals = values(attr['NORMAL'],3)
    uv = values(attr['TEXCOORD_0'],2)
    assert len(pts)==len(normals)==len(uv)>0 and len(pts)%3==0
    assert all(math.isfinite(v) and abs(v)<1.3 for p in pts for v in p)
    assert all(abs(math.hypot(*n)-1)<1e-5 for n in normals)
    assert all(0<u<1 and v==.5 and u*16%1==.5 for u,v in uv)
    if mesh['name'].endswith('Head'):
        heads[mesh['name'][:-4]] = tuple(pts)
    triangles+=len(pts)//3
assert len(set(heads.values()))==17
for key,low,high in [('tharun',5.1,5.7),('durgan',.95,1.35),('grivak',.8,1.25),
                     ('drakhen',1.8,2.6),('gharok',1.85,2.35)]:
    crown = max(y for _,y,_ in heads[key])*(1.17 if key=='grivak' else 1)
    height = looks[key]['scale']*(1.468+crown)
    error = 0 if key=='tharun' else .025
    assert low<=height*(1-error) and height*(1+error)<=high,(key,height)
if (ROOT/'tools/towns_c/wardrobe.py').exists() and (ROOT/'tools/lineages_c/forge.py').exists():
    sys.path.insert(0,str(ROOT/'tools/lineages_c'))
    from forge import build
    assert build()==binary
    print('Rebuild exactly matches GLB')
print(len(residents),'speakers,',len(looks),'lineages,',len(expected),'meshes,',triangles,'triangles in library')
