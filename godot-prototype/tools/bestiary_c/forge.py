"""Build the bestiary from the live rig library. Python 3, no external packages."""
import base64
import functools
import json
import math
import struct
import zlib
from pathlib import Path
from sculpt import ROOT, sculpt, Carving

OUT=ROOT/'assets/edran_bestiary_c'
REGISTRY=ROOT/'assets/edran_creatures_v2/registry.json'
# skin, mane, cloth, piping, eyes. Other channels follow the town wardrobe.
DYES={
 'archer':'bc8165 302332 31514b 79a475 d4ff90',
 'archerS':'dfcdad 433748 643047 b17a59 ffac5f',
 'cultist':'66536a 282038 772f50 d98a60 ffda84',
 'mage':'855b58 312038 394775 86bfe5 b3faff',
 'knight':'806a63 262537 993c30 b3793e f4975b',
 'ghoul':'88a273 4b303c 5b3535 b7996f baff50',
 'ogre':'a06950 583427 6f382a a64c37 ffea7b',
 'treant':'664235 3d3431 4c6840 92ae50 d7ff58',
 'imp':'ad5445 512532 793444 ff9e52 ffee78',
 'lavaImp':'793933 351e2b bf432f ff812c fff489',
 'wolf':'88776a 463f43 704a42 e1c897 ffa041',
 'wolfdark':'473b58 211c35 513363 996799 ff6b82',
 'frostwolf':'a0bfd5 4d6481 345672 d4f6ff 36ffff',
 'ghost':'85bfc5 303a59 506f82 85ebe4 d7fff2',
 'wraith':'615982 332545 442954 b188f6 ff91ff',
 'scorp':'b67839 563725 5c3a2c eaaa55 b6fc50',
 'bat':'653f51 2a212d 7c3b55 c16c61 ffce56',
 'slime':'429477 18292a 318679 74c059 eaff60',
 'goblin-forest':'789444 413124 9a4530 e47955 fff177',
 'goblin-ash':'a7844c 4c2228 3c526b b39864 ffcf78',
 'skeleton-crypt':'d0c4a4 463748 483646 698884 7fffe4',
 'skeleton-citadel':'d6a97d 363038 762e33 b53831 ff6637',
 'spider-cave':'624752 312535 583657 c78762 ff445d',
 'spider-ash':'a84c32 462839 992f2e f1ae43 ffec68',
 'golem-frost':'7bbcc5 244667 214758 7fcdda bfffff',
 'golem-abyss':'6e6386 241e37 462c55 a07bad fe7aff',
 'frost_guardian':'74b0cd 243950 37647e 83d2ec d4ffff',
 'coloso-magma':'763324 3b2731 5f221e f46e28 ffff92',
 'rey-esqueleto':'ebd5ad 331f29 891c32 e0aa44 ffa842',
 'matriarca-arana':'782c4a 3e2532 602532 d9a653 ffdc52',
 'senor-vacio':'44346a 241934 5b3388 c478b7 75ffff',
 'dragon-ancestral':'914535 4f2432 853445 e8a657 fff398'
}


def chunk(kind,data):
    return struct.pack('>I',len(data))+kind+data+struct.pack('>I',zlib.crc32(kind+data))


@functools.lru_cache(None)
def atlas(key):
    skin,hair,coat,trim,eyes=DYES[key].split()
    iron={'coloso-magma':'522d30','golem-abyss':'362e4a','frost_guardian':'46668d',
          'golem-frost':'407488','scorp':'b4763a','senor-vacio':'473164'}.get(key,'485061')
    palette=[skin,hair,coat,'423544',trim,'724531','e4ae62','fff0cb','160f24','6e3536',iron,
             eyes,'3c2828','bc8664','7c513a','a3b3c7']
    # Hand-designed swatches. Leather grain, woven diagonals, hammered metal
    # and overlapping scales. Every UV stays inside its own padded square.
    colors=list(map(bytes.fromhex,palette))
    raw=bytearray()
    for y in range(256):
        raw.append(0)
        for x in range(256):
            ch=y//64*4+x//64
            u,v=x%64,y%64
            grain=(((x*113+y*313+x*y*71) ^ (x<<3))%113)/112-.5
            amount=.89+.25*v/64+.136*grain
            if ch in (2,3,4):
                amount+=.061*math.sin((u+v)*1.57)+.045*math.cos((u-v)*1.57)
                if (u+v)%23==0: amount+=.081
            if ch in (6,10,15):
                amount+=.176*math.cos((u-v)*.109)+.17*(u%29==v//6)
            if ch==0 and key in ('dragon-ancestral','scorp','matriarca-arana','spider-cave','spider-ash'):
                amount-=.204*((v+round(3*math.cos(u*.52)))%9<2)
            raw.extend(max(0,min(255,round(c*amount))) for c in colors[ch])
    return (b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',256,256,8,2,0,0,0))+
            chunk(b'IDAT',zlib.compress(raw,6))+chunk(b'IEND',b''))


def source(path):
    raw=path.read_bytes()
    if raw[:4]==b'glTF':
        end=20+struct.unpack_from('<I',raw,12)[0]
        return json.loads(raw[20:end]),raw[end+8:]
    d=json.loads(raw)
    return d,base64.b64decode(d['buffers'][0]['uri'].split(',')[1])


def read(d,buf,i):
    a=d['accessors'][i]
    v=d['bufferViews'][a['bufferView']]
    offset=v.get('byteOffset',0)+a.get('byteOffset',0)
    return buf[offset:offset+v['byteLength']]


class Writer:
    def __init__(self,src,raw,legacy):
        self.buf=bytearray()
        self.doc=dict(asset=dict(version='2.0',generator='Edran C · Bestiario 092'),scene=0,
                      scenes=src['scenes'],nodes=[],meshes=[],bufferViews=[],accessors=[],
                      animations=src['animations'])
        self.ids={}
        for i,n in enumerate(src['nodes']):
            if 'mesh' in n and 'skin' not in n and legacy:
                continue
            self.ids[i]=len(self.ids)
            self.doc['nodes'].append({k:v for k,v in n.items() if k!='mesh'})
        for n in self.doc['nodes']+self.doc['scenes']:
            field='nodes' if 'nodes' in n else 'children'
            if field in n:
                n[field]=[self.ids[i] for i in n[field] if i in self.ids]
                if not n[field]: del n[field]
        remap={}
        def copy(i):
            if i not in remap:
                a=src['accessors'][i].copy()
                view=src['bufferViews'][a['bufferView']]
                start=view.get('byteOffset',0)
                a['bufferView']=self.push(raw[start:start+view['byteLength']])
                if 'byteStride' in view:
                    self.doc['bufferViews'][-1]['byteStride']=view['byteStride']
                remap[i]=len(self.doc['accessors'])
                self.doc['accessors'].append(a)
            return remap[i]
        for anim in self.doc['animations']:
            for channel in anim['channels']:
                t=channel['target']
                t['node']=self.ids[t['node']]
            for sampler in anim['samplers']:
                for field in ('input','output'):
                    sampler[field]=copy(sampler[field])
        if 'skins' in src:
            self.doc['skins']=[s.copy() for s in src['skins']]
            for skin in self.doc['skins']:
                skin['inverseBindMatrices']=copy(skin['inverseBindMatrices'])

    def push(self,data):
        self.buf.extend(bytes(-len(self.buf)%4))
        self.doc['bufferViews'].append(dict(buffer=0,byteOffset=len(self.buf),byteLength=len(data)))
        self.buf.extend(data)
        return len(self.doc['bufferViews'])-1

    def attribute(self,rows,integer=False):
        width=len(rows[0])
        data=b''.join(struct.pack('<'+str(width)+('B' if integer else 'f'),*p) for p in rows)
        self.doc['accessors'].append(dict(bufferView=self.push(data),componentType=5121 if integer else 5126,
            count=len(rows),type='VEC'+str(width),min=list(map(min,zip(*rows))),max=list(map(max,zip(*rows)))))
        return len(self.doc['accessors'])-1

    def mesh(self,node,groups,legacy):
        pts,ns,uv,weights=[],[],[],[]
        for group,joint in groups:
            for mat,verts in group.faces.items():
                for v,n in verts:
                    axis=max(range(3),key=lambda i:abs(n[i]))
                    a,b=(v[(axis+1)%3],v[(axis+2)%3])
                    uv.append(((mat%4+.5+.426*math.tanh(a*2.9))/4,
                               (mat//4+.5+.426*math.tanh(b*2.9))/4))
                    if legacy:
                        v=(16*v[2],16*v[1],-16*v[0])
                        n=(n[2],n[1],-n[0])
                    pts.append(v)
                    ns.append(n)
                    if joint is not None: weights.append((joint,0,0,0))
        attrs=dict(POSITION=self.attribute(pts),NORMAL=self.attribute(ns),TEXCOORD_0=self.attribute(uv))
        if weights:
            attrs.update(JOINTS_0=self.attribute(weights,True),WEIGHTS_0=self.attribute([(1,0,0,0)]*len(pts)))
        node['mesh']=len(self.doc['meshes'])
        self.doc['meshes'].append(dict(name='cut_'+node['name'],primitives=[dict(attributes=attrs,material=0)]))

    def finish(self,key):
        d=self.doc
        d['images']=[dict(name='tejido_'+key,mimeType='image/png',bufferView=self.push(atlas(key)))]
        d['textures']=[dict(source=0)]
        d['materials']=[dict(name='esmaltado_'+key,pbrMetallicRoughness=dict(
            baseColorTexture=dict(index=0),metallicFactor=.095,roughnessFactor=.765))]
        d['buffers']=[dict(byteLength=len(self.buf))]
        self.buf.extend(bytes(-len(self.buf)%4))
        head=json.dumps(d,separators=(',',':')).encode()
        head+=b' '*(-len(head)%4)
        return struct.pack('<4sIII4s',b'glTF',2,28+len(head)+len(self.buf),len(head),b'JSON')+head+struct.pack('<I4s',len(self.buf),b'BIN\0')+self.buf


def frost_groups(d,raw,parts):
    # Transform bone-local pieces into bind space using the inverse of each
    # rigid inverse bind matrix. Retain the original skin and its joint order.
    skin=d['skins'][0]
    matrices=read(d,raw,skin['inverseBindMatrices'])
    for i,idx in enumerate(skin['joints']):
        inv=struct.unpack_from('<16f',matrices,64*i)
        piece=parts[d['nodes'][idx]['name']]
        def rotate(v,point):
            q=(v[2],v[1],-v[0])
            return tuple(sum(inv[j*4+l]*(q[l]-inv[12+l]*point) for l in range(3)) for j in range(3))
        result=Carving()
        for m,vs in piece.faces.items():
            result.faces[m]=[(rotate(v,1),rotate(n,0)) for v,n in vs]
        yield result,i


def align_spider_stride(nodes,parts):
    # The legacy rig's lift points down with the sculpt's outward legs.
    # Change basis once for all eight pivots. The compensating half-turn
    # keeps the bind pose and horizontal swing; no new animation samples.
    rig=next(n for n in nodes if n['name'].startswith('rig-'))
    legs=[i for i in rig['children'] if nodes[i]['name'].startswith('leg')]
    assert len(legs)==8
    rig['children']=[i for i in rig['children'] if i not in legs]+[len(nodes)]
    nodes.append(dict(name='stride',rotation=[0,1,0,0],children=legs))

    def turn(v):
        return -v[0],v[1],-v[2]

    for i in legs:
        node=nodes[i]
        node['translation']=turn(node['translation'])
        faces=parts[node['name']].faces
        for mat,verts in faces.items():
            faces[mat]=[(turn(p),turn(n)) for p,n in verts]


def build(path):
    d,raw=source(path)
    legacy=path.parent.name=='edran_creatures'
    key=path.stem.removesuffix('-lod1')
    kind=key.split('-')[0] if key.startswith(('skeleton-','spider-','goblin-','golem-')) else key
    joints={}
    for n in d['nodes']:
        x,y,z=n.get('translation',[0,0,0])
        joints[n['name']]=(-z/16,y/16,x/16) if legacy else (x,y,z)
    parts=sculpt(kind,joints,legacy,key!=path.stem)
    writer=Writer(d,raw,legacy)
    if kind in ("spider","matriarca-arana"):
        align_spider_stride(writer.doc["nodes"],parts)
    nodes={n['name']:n for n in writer.doc['nodes']}
    if 'skins' in d:
        writer.mesh(nodes['GuardianSculpt'],frost_groups(d,raw,parts),False)
    else:
        for name,piece in parts.items():
            writer.mesh(nodes[name],[(piece,None)],legacy)
    return writer.finish(key)


def originals():
    paths={lod['resourcePath'] for m in json.loads(REGISTRY.read_text())['models'].values() for lod in m['lods']}
    return [ROOT/path.removeprefix('res://') for path in sorted(paths)]


if __name__=='__main__':
    OUT.mkdir(parents=True,exist_ok=True)
    for path in originals():
        (OUT/(path.stem+'.glb')).write_bytes(build(path))
    print(len(originals()),'models')
