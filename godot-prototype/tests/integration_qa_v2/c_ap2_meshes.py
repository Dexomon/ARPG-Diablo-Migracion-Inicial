"""Read shipped geometry, not a mock of the editor. No Godot or save access."""
from pathlib import Path
import importlib.util
import json
import struct
import math
from itertools import product

root=Path(__file__).resolve().parents[2]


def catalog(path,name):
    return json.JSONDecoder().raw_decode((root/path).read_text().split('const '+name+' := ')[1])[0]


def meshes(path):
    blob=(root/path).read_bytes()
    magic,version,length,size,tag=struct.unpack_from('<4sIIII',blob)
    assert magic==b'glTF' and version==2 and length==len(blob) and tag==0x4e4f534a
    doc=json.loads(blob[20:20+size])
    buf=memoryview(blob)[28+size:]
    assert len(buf)==doc['buffers'][0]['byteLength']
    result={}
    for node in doc['nodes']:
        if 'mesh' not in node: continue
        name=node['name']
        assert name not in result
        mesh=doc['meshes'][node['mesh']]
        assert len(mesh['primitives'])==1
        data={}
        for key,index in mesh['primitives'][0]['attributes'].items():
            desc=doc['accessors'][index]
            view=doc['bufferViews'][desc['bufferView']]
            start=view['byteOffset']
            block=buf[start:start+view['byteLength']]
            fmt='<ff' if key=='TEXCOORD_0' else '<fff'
            assert desc['componentType']==5126 and len(block)==struct.calcsize(fmt)*desc['count']
            data[key]=list(struct.iter_unpack(fmt,block))
        pts=data['POSITION']
        assert len(pts)%3==0 and len(pts)==len(data['NORMAL'])==len(data['TEXCOORD_0'])
        assert all(abs(math.hypot(*n)-1)<.00001 for n in data['NORMAL'])
        assert all(abs(p)<2 for point in pts for p in point)
        assert all(v==.5 and 0<u<1 and (16*u)%1==.5 for u,v in data['TEXCOORD_0'])
        for i in range(0,len(pts),3):
            a,b,c=pts[i:i+3]
            u=[q-p for p,q in zip(a,b)]
            v=[q-p for p,q in zip(a,c)]
            assert sum((u[j-2]*v[j-1]-u[j-1]*v[j-2])*data['NORMAL'][i][j] for j in range(3))>1e-11
        result[name]=(len(pts)//3,tuple(pts))
    return result


spec=importlib.util.spec_from_file_location('heroines',root/'tools/lineages_c/heroines.py')
forge=importlib.util.module_from_spec(spec)
spec.loader.exec_module(forge)
assert forge.build()==forge.OUT.read_bytes()
assert forge.kin.build()==forge.kin.OUT.read_bytes()
assets=meshes(forge.OUT)
wardrobe=meshes('assets/edran_towns_c/wardrobe.glb')
kin=meshes('assets/edran_lineages_c/kin.glb')
lineages=catalog('scripts/integration_c/encargo_lineages.gd','LOOKS')
src='scripts/character/appearance.gd'
styles=catalog(src,'STYLES')
equipment=catalog(src,'EQUIPPED')
assert set(lineages)==set(forge.FORMS) and len(lineages)==18
assert set(forge.CLASSES)=={c.replace('í','i') for c in styles} and len(styles)==7
assert len(assets)==115
heads=[v[1] for k,v in assets.items() if 'Face' in k]
assert len(set(heads))==len(heads)==40
for k in lineages:
    for i in range(6 if k=='human' else 2):
        assert assets[k+'Face'+str(i)][1]!=(wardrobe['face'+str(i)] if k=='human' else kin[k+'Head'])[1]
for i in [0,2,3,4,5,6]:
    assert len({assets[k+'Coat'+str(i)][1] for k in forge.CLASSES})==7
# AP4: check the baked silhouettes in metres across all three builds.
def section(mesh,height):
    ring=[(abs(x),z) for x,y,z in assets[mesh][1] if abs(y-height)<.00001]
    return max(x for x,z in ring),max(z for x,z in ring)


waists=[]
for i in range(3):
    body='tunic'+str(i)
    waist=section(body,.178)
    front=section(body,.393)
    assert waist[0]<section(body,.005)[0] and waist[1]<front[1]
    assert front[1]>section(body,.518)[1]
    waists.append(waist[0])
assert waists[2]<waists[0]<waists[1]
for index in catalog(src,'SHAPES')['lower']:
    name='hem'+str(index)
    assert section(name,-.096)[0]>section(name,.05)[0]>max(waists)
for cls in forge.CLASSES:
    for i in (2,5):
        plate=cls+'Coat'+str(i)
        assert section(plate,.393)[1]>section(plate,.172)[1]
    for i in range(2):
        sleeve=assets[cls+'Sleeve'+str(i)][1]
        assert math.isclose(min(y for x,y,z in sleeve),-.31,abs_tol=1e-6)
assert all('detail'+str(i) in assets for i in (0,1,2,3,4,5,7,8))
all_parts={**wardrobe,**assets,**kin}
cases=[]
for cls,k,mask,helmet in product(styles,lineages,range(64),(False,True)):
    p=styles[cls]
    base=cls.replace('í','i')
    head,plate,_,leg,calf,shoe,charm=equipment[cls]
    chest,boots=bool(mask&2),bool(mask&8)
    build=p[2] if k=='human' else lineages[k]['build']
    parts=[k+'Face'+str(p[0] if k=='human' else 0),'tunic'+str(build),
           base+'Coat'+str(plate if chest else p[3]),'hem'+str(p[4])]
    if k=='human':
        cut=head if mask&1 and helmet else p[1]
        parts.append(('cut' if cut<4 else 'haircut')+str(cut))
    if k+'Mantle' in kin and not chest: parts.append(k+'Mantle')
    if k+'Tail' in kin: parts.append(k+'Tail')
    accessory=charm if mask&16 else p[9]
    parts.append('detail'+str(4 if k+'Tail' in parts and accessory in (8,9) else accessory))
    parts.extend([base+'Sleeve'+str(int(chest)), 'wrist'+str(2 if mask&4 else p[5]),
                  'leg'+str(leg if boots else p[6]),'calf'+str(calf if boots else p[7]),
                  'vaelunHoof' if k=='vaelun' and not boots else 'shoe'+str(shoe if boots else p[8])]*2)
    cases.append(sum(all_parts[name][0] for name in parts))
assert len(cases)==16128
print('Female GLB:',len(assets),'meshes,',sum(x[0] for x in assets.values()),'triangles, 40 unique faces')
print('Wardrobe projections:',len(cases),'triangles per actor excluding procedural jewelry and weapons:',min(cases),max(cases))

# C-AP5. The optional sets share the existing head and lower limb banks.
spec=importlib.util.spec_from_file_location('attire',root/'tools/lineages_c/battle_attire.py')
attire=importlib.util.module_from_spec(spec)
spec.loader.exec_module(attire)
assert attire.build()==attire.OUT.read_bytes()
costumes=meshes(attire.OUT)
assert len(costumes)==66
assert set(catalog(src,'ATTIRE_LABELS'))=={'classic','vesper',*attire.STYLES}
for sex,cut in product(('m','f'),attire.STYLES):
    key=sex+cut
    assert len({costumes[key+'Top'+c][1] for c in forge.CLASSES})==7
    assert len({costumes[key+'Body'+str(i)][1] for i in range(3)})==3
    for plate in ('0','1'):
        arm=costumes[key+'Arm'+plate][1]
        assert math.isclose(min(y for x,y,z in arm),-.316,abs_tol=1e-6)
        assert max(x for x,y,z in arm)>0 and min(x for x,y,z in arm)<0
for cut in attire.STYLES:
    for build in range(3):
        widths=[max(x for x,y,z in costumes[sex+cut+'Body'+str(build)][1]) for sex in ('m','f')]
        assert widths[0]>widths[1]
profiles=0
for cls,k,sex,cut,mask,helmet in product(styles,lineages,('m','f'),attire.STYLES,range(64),(False,True)):
    p=styles[cls]
    key=sex+cut
    build=p[2] if k=='human' else lineages[k]['build']
    top=cls.replace('í','i')
    required=[key+'Body'+str(build),key+'Top'+top,key+'Arm'+str(int(bool(mask&2))),
              'clasp'+str(int(bool(mask&16)))]
    assert all(part in costumes for part in required)
    if k=='human':
        hair=equipment[cls][0] if helmet and mask&1 else p[1]
        assert ('cut' if sex=='f' and hair<4 else 'haircut')+str(hair) in all_parts
        assert ('humanFace' if sex=='f' else 'face')+str(p[0]) in all_parts
    else:
        assert k+('Face0' if sex=='f' else 'Head') in all_parts
    assert ('hem' if sex=='f' else 'lower')+str(p[4]) in all_parts
    profiles+=1
assert profiles==64512
print('AP5:',len(costumes),'meshes,',sum(v[0] for v in costumes.values()),'triangles,',profiles,'projections')

# C-AP6. Check every selectable lower cut and class emblem in the shipped bank.
cuts=catalog(src,'SHAPES')['lower']
assert len({costumes['fvesperTop'+cls][1] for cls in forge.CLASSES})==7
assert len({costumes['fvesperBody'+str(i)][1] for i in range(3)})==3
assert len({costumes['fvesperHem'+str(i)][1] for i in cuts})==4
assert not any(name.startswith('mvesper') for name in costumes)
for plate in ('0','1'):
    arm=costumes['fvesperArm'+plate][1]
    assert math.isclose(min(y for x,y,z in arm),-.316,abs_tol=1e-6)
vesper_count=0
for cls,k,mask,helmet,lower in product(styles,lineages,range(64),(False,True),cuts):
    p=styles[cls]
    head,_,_,leg,calf,shoe,_=equipment[cls]
    build=p[2] if k=='human' else lineages[k]['build']
    required=['fvesperBody'+str(build),'fvesperTop'+cls.replace('í','i'),
              'fvesperArm'+str(int(bool(mask&2))),'fvesperHem'+str(lower),
              'clasp'+str(int(bool(mask&16)))]
    assert all(part in costumes for part in required)
    assert k+'Face'+str(p[0] if k=='human' else 0) in all_parts
    if k=='human':
        hair=head if helmet and mask&1 else p[1]
        assert ('cut' if hair<4 else 'haircut')+str(hair) in all_parts
    boots=bool(mask&8)
    assert 'leg'+str(leg if boots else p[6]) in all_parts
    assert 'calf'+str(calf if boots else p[7]) in all_parts
    assert ('vaelunHoof' if k=='vaelun' and not boots else 'shoe'+str(shoe if boots else p[8])) in all_parts
    vesper_count+=1
assert vesper_count==64512
print('AP6:',vesper_count,'Víspera projections with four lower cuts')
