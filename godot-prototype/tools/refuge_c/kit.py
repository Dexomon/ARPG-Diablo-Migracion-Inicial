"""Small offline builder. Metres, Y up, doors face +Z. One indexed surface per prop."""
import json
import math
from pathlib import Path
import struct
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT/'tools/towns_c'))
from wardrobe import Piece

OUT = ROOT/'assets/edran_refuge_c'
DARK,WOOD,OAK,HONEY = '302229','5c3729','8d5132','bf8150'
BASE,STONE,EDGE,LIME = '373b49','686371','a69889','d0b89a'
IRON,GOLD,LIGHT,JADE = '414758','e1a348','ffcf70','38877a'
RED,INK = '9e3942','191e2b'


def tint(c,k):
    return ''.join('%02x'%min(255,round(i*k)) for i in bytes.fromhex(c))


class Part(Piece):
    def floor(self,c,x,y,z,w,d):
        self.quad(c,(x-w/2,y,z+d/2),(x+w/2,y,z+d/2),(x+w/2,y,z-d/2),(x-w/2,y,z-d/2))

    def post(self,c,x,z,r,h,y=0,n=10,tip=None):
        self.ring(c,[(y,r,r),(y+h,tip or r,tip or r)],n,x,z)

    def arch(self,c,x,y,z,r,border,depth=.08,n=12):
        for i in range(n):
            t = math.pi*(i+.5)/n
            self.box(c,x+math.cos(t)*r,y+math.sin(t)*r,z,border,math.pi*r/n,depth,t)

    def stud(self,c,x,y,z,r):
        self.box(c,x,y,z,r*1.5,r*1.5,.069,math.pi/4)

    def window(self,x,y,z,r,glass=LIGHT):
        self.box(DARK,x,y,z,2*r+.19,1.25,.11)
        self.box(glass,x,y,z+.064,2*r,1.09,.05)
        for sign in [-1,1]:
            self.box(WOOD,x+sign*(r+.18),y,z+.03,.25,1.23,.14)
            self.box(OAK,x+sign*(r+.18),y+.44,z+.11,.27,.1,.065)
            self.box(OAK,x+sign*(r+.18),y-.44,z+.11,.27,.1,.065)
        self.box(WOOD,x,y,z+.12,.084,1.15,.05)
        self.box(WOOD,x,y+.14,z+.121,2*r,.075,.05)
        self.box(HONEY,x,y-.67,z+.11,2*r+.61,.14,.34)

    def door(self,x,z,r=.92,stone=EDGE):
        self.box(INK,x,1.03,z,2*r+.18,2.1,.09)
        for i in range(10):
            dx=r*((i+.5)/5-1)
            h=2+math.sqrt(r*r-dx*dx)
            self.box(OAK if i%2 else WOOD,x+dx,h/2,z+.067,r*.184,h,.105)
        self.arch(stone,x,2,z+.08,r+.12,.26,.32)
        for s in [-1,1]:
            for i in range(5):
                self.box(stone,x+s*(r+.13),.2+i*.4,z+.085,.28,.378,.32)
            for y in (.5,1.67):
                self.box(IRON,x+s*r*.58,y,z+.14,r*.91,.115,.075)
                for u in (.24,.86):self.stud(GOLD,x+s*r*u,y,z+.19,.055)
            self.stud(GOLD,x+s*.16,1.06,z+.21,.116)
        self.box(EDGE,x,.045,z+.25,r*2+.69,.09,.68)

    def barrel(self,x,z,y=.05,r=.42):
        self.ring(OAK,[(y,r*.85,r*.85),(y+.54,r,r),(y+1.06,r*.87,r*.87)],10,x,z)
        for h in (.12,.81):
            self.post(IRON,x,z,r*.99,.09,y+h)
        self.post(HONEY,x,z,.73*r,.05,y+1.043)

    def crate(self,x,z,y=.06,w=1):
        self.box(OAK,x,y+.43,z,w,.86,w*.82)
        for s in [-1,1]:
            self.box(HONEY,x+s*w*.43,y+.43,z,.11,.89,w*.84)
            self.box(WOOD,x,y+.43+s*.35,z,w+.04,.1,.86*w)
        self.box(WOOD,x,y+.43,z+.43*w,w*.94,.12,.058,.58)

    def lantern(self,x,y,z):
        self.post(LIGHT,x,z,.19,.41,y,6)
        self.post(DARK,x,z,.284,.21,y+.41,6,.062)
        self.post(GOLD,x,z,.25,.08,y-.05,6)
        for s in (-1,1):self.box(DARK,x+s*.155,y+.2,z,.036,.467,.118)


def pack(name,objects):
    """Keep repeated houses instanced. Positions are local to each object's anchor."""
    buf=bytearray()
    doc=dict(asset=dict(version='2.0',generator='Edran 078C'),scene=0,scenes=[dict(nodes=[0])],
             nodes=[dict(name=name,children=[])],meshes=[],accessors=[],bufferViews=[],
             materials=[dict(name='Pigment',pbrMetallicRoughness=dict(metallicFactor=0,roughnessFactor=.83))])
    def channel(rows,kind='VEC3'):
        start=len(buf)
        scalar=kind=='SCALAR'
        fmt='<I' if scalar else '<3f'
        buf.extend(b''.join(struct.pack(fmt,*row) for row in rows))
        doc['bufferViews'].append(dict(buffer=0,byteOffset=start,byteLength=len(buf)-start,target=34963 if scalar else 34962))
        doc['accessors'].append(dict(bufferView=len(doc['bufferViews'])-1,componentType=5125 if scalar else 5126,
            count=len(rows),type=kind,min=list(map(min,zip(*rows))),max=list(map(max,zip(*rows)))))
        return len(doc['accessors'])-1
    refs={}
    for key,obj,pos,angle in objects:
        if obj not in refs:
            points={}
            indices=[]
            for hexcode,vertices in obj.faces.items():
                linear=tuple((c/255)**2.2 for c in bytes.fromhex(hexcode))
                for v,n in vertices:
                    t=(tuple(v),tuple(n),linear)
                    indices.append((points.setdefault(t,len(points)),))
            p,n,c=zip(*points)
            attrs=dict(POSITION=channel(p),NORMAL=channel(n),COLOR_0=channel(c))
            refs[obj]=len(doc['meshes'])
            doc['meshes'].append(dict(name=key,primitives=[dict(attributes=attrs,material=0,indices=channel(indices,'SCALAR'))]))
        doc['nodes'][0]['children'].append(len(doc['nodes']))
        doc['nodes'].append(dict(name=key,mesh=refs[obj],translation=pos,rotation=[0,math.sin(angle/2),0,math.cos(angle/2)]))
    doc['buffers']=[dict(byteLength=len(buf))]
    desc=json.dumps(doc,separators=(',',':')).encode()
    desc+=b' '*(-len(desc)%4)
    return (struct.pack('<4sIIII',b'glTF',2,28+len(desc)+len(buf),len(desc),0x4e4f534a)
            +desc+struct.pack('<I4s',len(buf),b'BIN\0')+buf)
