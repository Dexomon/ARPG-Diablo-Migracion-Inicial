"""Offline guardrails. This does not execute the Godot physics solver."""
import base64
from collections import Counter
import json
import math
from pathlib import Path
import re
import struct

ROOT=Path(__file__).resolve().parents[2]


def load_asset(path):
    raw=path.read_bytes()
    if raw[:4]==b'glTF':
        size=struct.unpack_from('<I',raw,12)[0]
        return json.loads(raw[20:20+size]),raw[28+size:]
    doc=json.loads(raw)
    uri=doc['buffers'][0]['uri']
    return doc,base64.b64decode(uri.split(',')[1]) if uri.startswith('data:') else (path.parent/uri).read_bytes()


def vectors(doc,buf,accessor):
    a=doc['accessors'][accessor]
    view=doc['bufferViews'][a['bufferView']]
    assert a['type']=='VEC3' and a['componentType']==5126
    start=view.get('byteOffset',0)+a.get('byteOffset',0)
    for i in range(a['count']):
        yield struct.unpack_from('<3f',buf,start+i*view.get('byteStride',12))


def tracks(paths):
    # Compare local translation tracks against their rest pose. Include the
    # ancestor scales (the older rigid rigs use 1/16 art units). This is a
    # bound on individual keys, not a world-space vertex or blending test.
    count=Counter()
    offsets=[]
    for path in paths:
        doc,buf=load_asset(path)
        parents={j:i for i,n in enumerate(doc['nodes']) for j in n.get('children',[])}
        for animation in doc['animations']:
            clip=re.split('[/_]',animation['name'])[-1]
            if clip not in ('idle','walk','attack'):continue
            count[clip]+=1
            for channel in animation['channels']:
                target=channel['target']
                if target['path']!='translation': continue
                i=target['node']
                rest=doc['nodes'][i].get('translation',[0,0,0])
                scale=1
                while i in parents:
                    i=parents[i]
                    scale*=max(map(abs,doc['nodes'][i].get('scale',[1,1,1])))
                sample=animation['samplers'][channel['sampler']]
                assert sample.get('interpolation','LINEAR') in ('LINEAR','STEP')
                for v in vectors(doc,buf,sample['output']):
                    step=math.dist(rest,v)*scale
                    assert math.isfinite(step) and step<1, (path,clip,rest,v)
                    offsets.append((step,path.name,clip))
    assert all(count[c]==len(paths) for c in ('idle','walk','attack')),count
    print(len(paths),'files',sum(count.values()),'clips',len(offsets),'translation keys, max',max(offsets))


def control():
    code=(ROOT/'scripts/enemy.gd').read_text()
    plane=float(re.search(r'const GROUND_Y := ([.0-9]+)',code)[1])
    assert 0<=plane<.01
    def body(name):
        return code.split('func '+name+'(',1)[1].split('\nfunc ',1)[0]
    for name in ('_ready','_wake_region_actor','restore_v2_survivor'):
        assert '_ground_body()' in body(name)
    for rule in ('axis_lock_linear_y = true','platform_floor_layers = 0','platform_wall_layers = 0',
                 'PLATFORM_ON_LEAVE_DO_NOTHING','MOTION_MODE_FLOATING'):
        assert rule in body('_ready')
    assert 'position.y = GROUND_Y' in body('_ground_body') and 'velocity.y = 0.0' in body('_ground_body')
    physics=body('_physics_process')
    assert physics.index('_ground_body()')<physics.index('not is_instance_valid(target)')
    assert physics.index('Vector3(desired.x,0.0,desired.z)')<physics.index('move_and_slide()')<physics.rindex('_ground_body()')
    assert 'velocity.y -' not in physics and 'visual.position=heading*pose.z+Vector3.UP*rise' in body('_pose')
    assert 'telegraph.top_level = true' in code
    assert 'Vector3(origin.x,.035,origin.z)' in (ROOT/'scripts/integration/encounter_attack.gd').read_text()
    # Counterexample for the old velocity recurrence. Simulated initial value,
    # not a claim that a particular pack produced this impulse in Godot.
    for fps in (30,60,120):
        heights=[]
        for initial in (4.,8.,16.,24.):
            y=0.
            vy=initial
            peak=0.
            for frame in range(1,6*fps+1):
                vy-=9.8/fps
                y+=vy/fps
                peak=max(peak,y)
                if y<0:break
            assert y<0 and abs(peak-initial**2/19.6)<initial/fps
            heights.append(round(peak,3))
        print(fps,'Hz, old injected apex (4/8/16/24 m/s)',heights)


if __name__=='__main__':
    control()
    registry=json.loads((ROOT/'assets/edran_creatures_v2/registry.json').read_text())
    sources={ROOT/l['resourcePath'].removeprefix('res://') for m in registry['models'].values() for l in m['lods']}
    tracks(sorted(sources))
    revised=ROOT/'assets/edran_bestiary_c'
    if revised.is_dir():
        tracks(sorted(revised/(p.stem+'.glb') for p in sources))
