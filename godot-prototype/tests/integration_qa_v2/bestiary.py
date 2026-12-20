"""Verify the actual exported geometry and compare every animation channel to source."""
import hashlib
import json
import math
from pathlib import Path
import struct
import sys

sys.dont_write_bytecode=True
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/'tools/bestiary_c'))
from forge import ROOT, OUT, REGISTRY, build, originals, source, read


def signature(d,buf):
    for clip in d['animations']:
        for channel in clip['channels']:
            target=channel['target']
            joint=d['nodes'][target['node']]['name']
            s=clip['samplers'][channel['sampler']]
            yield (clip['name'],joint,target['path'],s.get('interpolation','LINEAR'),
                   read(d,buf,s['input']),read(d,buf,s['output']))


def records(d,b,i):
    a=d['accessors'][i]
    fmt='<'+a['type'][-1]+('B' if a['componentType']==5121 else 'f')
    rows=list(struct.iter_unpack(fmt,read(d,b,i)))
    assert len(rows)==a['count']
    return rows


def inspect(path):
    target=OUT/(path.stem+'.glb')
    assert target.read_bytes()==build(path),target
    old,raw=source(path)
    d,b=source(target)
    tracks=list(signature(d,b))
    assert tracks==list(signature(old,raw)),path
    if 'skins' in old:
        assert d['skins'][0]['joints']==old['skins'][0]['joints']
        assert read(d,b,d['skins'][0]['inverseBindMatrices'])==read(old,raw,old['skins'][0]['inverseBindMatrices'])
    tris=0
    for mesh in d['meshes']:
        assert len(mesh['primitives'])==1
        a=mesh['primitives'][0]['attributes']
        pos=records(d,b,a['POSITION'])
        assert len(pos)%3==0 and all(math.isfinite(v) for p in pos for v in p)
        tris+=len(pos)//3
        normals=records(d,b,a['NORMAL'])
        assert all(abs(math.hypot(*n)-1)<1e-4 for n in normals)
        uv=records(d,b,a['TEXCOORD_0'])
        assert len(pos)==len(uv)==len(normals)
        assert all(0<v<1 for pair in uv for v in pair)
        for i in range(0,len(pos),3):
            assert len({(int(x*4),int(y*4)) for x,y in uv[i:i+3]})==1
        if 'skins' in d:
            assert len(pos)==len(records(d,b,a['JOINTS_0']))
            assert all(0<=j[0]<11 for j in records(d,b,a['JOINTS_0']))
            assert all(sum(w)==1 for w in records(d,b,a['WEIGHTS_0']))
    view=d['bufferViews'][d['images'][0]['bufferView']]
    img=b[view['byteOffset']:view['byteOffset']+view['byteLength']]
    assert img.startswith(b'\x89PNG') and struct.unpack_from('>II',img,16)==(256,256)
    return tris,len(tracks),hashlib.sha256(img).digest()


def main():
    data=json.loads(REGISTRY.read_text())
    paths=originals()
    results={path.stem:inspect(path) for path in paths}
    assert len(paths)==len(results)==50
    assert len({r[2] for r in results.values()})==32
    assert len({row['family'] for row in data['entries'].values()})==27
    simple,full=[],[]
    for key,(tris,_,image) in results.items():
        assert 0<tris<2000
        if key.endswith('-lod1'):
            normal=results[key[:-5]]
            assert tris<normal[0] and image==normal[2]
            simple.append(tris)
            full.append(normal[0])
    assert len(simple)==18
    assert 'Bestiary.resolve(asset)' in (ROOT/'scripts/enemy.gd').read_text()
    print(len(data['entries']),'identities, 50 GLB, 32 atlases,',sum(t[1] for t in results.values()),
          'matching channels. Paired triangles',sum(full),'->',sum(simple))


if __name__=='__main__':
    main()
