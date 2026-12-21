"""Geometric QA against actual exported data and GLBs, independent of the engine."""
from collections import deque
import json
import math
from pathlib import Path
import re
import struct
import sys

root = Path(__file__).resolve().parents[2]
sys.dont_write_bytecode = True
sys.path.insert(0, str(root / 'tools/refuge_c'))
from build import PLAN, assets

source = PLAN.read_text()
def literal(key):
    return json.JSONDecoder().raw_decode(source.split('const '+key+' := ')[1])[0]

town, rooms = literal('TOWN'), literal('ROOMS')
points = {k:(float(x),float(z)) for k,x,z in re.findall(r'"(\w+)":Vector3\(([-.\d]+),0,([-.\d]+)\)',source)}
assert len(points)==12 and points['world']==(0,36)
nodes={}
for path,data in assets():
    assert path.read_bytes()==data, path
    if path==PLAN:
        continue
    tag,version,total,n,chunk=struct.unpack_from('<4sIII4s',data)
    assert (tag,version,total,chunk)==(b'glTF',2,len(data),b'JSON')
    doc=json.loads(data[20:20+n])
    blob=data[n+28:]
    assert len(blob)==doc['buffers'][0]['byteLength']
    def attrib(index):
        a=doc['accessors'][index]
        b=doc['bufferViews'][a['bufferView']]
        start=b['byteOffset']
        return list(struct.iter_unpack('<I' if a['type']=='SCALAR' else '<fff',blob[start:start+b['byteLength']]))
    for m in doc['meshes']:
        p=m['primitives'][0]
        xyz,normals,colors=[attrib(p['attributes'][k]) for k in ('POSITION','NORMAL','COLOR_0')]
        indices=attrib(p['indices'])
        assert len(xyz)==len(normals)==len(colors)
        assert len(indices)%3==0 and max(indices)[0]<len(xyz)
        assert all(math.isfinite(v) for pt in xyz for v in pt)
        assert all(0<=v<=1 for rgb in colors for v in rgb)
        assert all(abs(math.hypot(*n)-1)<1e-5 for n in normals)
    nodes[path.stem]={row['name']:tuple(row['translation'][::2]) for row in doc['nodes'] if 'mesh' in row}
    assert len(nodes[path.stem])==len(doc['nodes'])-1

def distance(pt,solid):
    x,z,w,d,_=solid
    return math.hypot(max(abs(x-pt[0])-w*.5,0),max(abs(z-pt[1])-d*.5,0))

def flood(cells,origin):
    todo=deque([origin])
    assert origin in cells
    reached={origin}
    while todo:
        x,z=todo.popleft()
        for other in ((x-1,z),(x+1,z),(x,z-1),(x,z+1)):
            if other in cells and other not in reached:
                todo.append(other)
                reached.add(other)
    return reached

assert len(town['buildings'])==16 and len(town['trees'])==8
assert set(town['occluders'])<=nodes['refuge'].keys()
for k in points.keys()-{'training'}:
    x,z=points[k]
    assert all(distance((x,z),b)>1.19 for b in town['solids']), k
    if k in rooms:
        a,b=nodes['refuge'][k]
        assert x==a and math.isclose(z-b,1.45), (k,x,z,a,b)
    if k in ('crypt','ruins','caverns'):
        assert math.dist((x,z),nodes['refuge'][k])==2
assert nodes['refuge']['South']==(0,38)
assert 'WorldArch' not in nodes['refuge'] and math.dist(points['world'], nodes['refuge']['South']) == 2

# Actual capsule radius .38. Sample the paving at .5 m with extra clearance.
road=set()
for x1,z1,x2,z2,w in town['roads']:
    for i in range(2*x1-2,2*x2+3):
        for j in range(2*z1-2,2*z2+3):
            if all(distance((i*.5,j*.5),s)>.53 for s in town['solids']):
                road.add((i,j))
visited=flood(road,(0,18))
for x,z in list(points.values())+[(0,0),(0,36)]+[(x,z+1.45) for _,x,z,w,d in town['buildings']]:
    assert (round(x*2),round(z*2)) in visited,(x,z)
print('5 GLBs and plan reproducible. 16 doorsteps, 11 active markers, 4 wall gates and plaza reachable on paving.')

catalog=(root/'scripts/interior_core/interior_catalog.gd').read_text()
props=json.JSONDecoder().raw_decode(catalog.split('const PROPS := ')[1])[0]
services=json.JSONDecoder().raw_decode(catalog.split('const SERVICE_IDS := ')[1])[0]
for key,room in rooms.items():
    rows=room['rows']
    w,h=len(rows[0]),len(rows)
    def world(pt):return (pt[0]*2-w+1,pt[1]*2-h+1)
    assert all(len(row)==w and row[0]==row[-1]=='#' for row in rows)
    assert rows[0]=='#'*w and rows[-1].count('.')==1 and rows[-1][w//2]=='.'
    cells={(x,z) for z,r in enumerate(rows) for x,v in enumerate(r) if v=='.'}
    entry=(w//2,h-2)
    exit_pt=(w//2,h-1)
    assert flood(cells,entry)==cells
    access={p for p in cells if all(distance(world(p),s)>.45 for s in room['solids'])}
    reachable=flood(access,entry)
    assert exit_pt in reachable
    ix=int(key[-1])
    assert [row[0] for row in room['services']]==[id.split('-')[0] for id in services[ix]]
    assert [row[0] for row in room['props']]==props[ix]
    used={entry,exit_pt}
    for name,x,z in room['services']+room['props']:
        assert (x,z) in cells-used, (key,name,x,z)
        used.add((x,z))
    for name,x,z in room['services']:
        assert (x,z) in reachable and (x,z+1) in reachable,(key,name)
    for i,(name,x,z) in enumerate(room['props']):
        assert nodes[key][name+str(i)]==world((x,z))
    print(key,len(cells),'floor cells,',len(room['services']),'contacts and return reachable around furniture.')
