"""Original Edran game meshes. Deterministic offline GLB & contact sheet, stdlib only.
The coordinates are stylized presentation coordinates, not manufacturing data.
Run from any directory: python tools/equipment_presentation/generate_models.py --group weapons
"""
import argparse, hashlib, json, math, struct, zlib
from pathlib import Path
ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / "assets/edran_equipment_3d"
TAU=math.tau
# Palette based on the original Edran 039A vector art, not external imagery.
MATS = {
    "steel": ("#8195a0", .85, .38), "edge": ("#dce6e9", .76, .25),
    "shadow": ("#34434e", .72, .48), "bronze": ("#bf9460", .72, .40),
    "leather": ("#403037", .0, .87), "wood": ("#765343", .0, .81),
    "crystal": ("#a9d0d6", .12, .21), "cord": ("#d7e2de", .0, .8),
}
def sub(a,b): return tuple(x-y for x,y in zip(a,b))
def add(a,b): return tuple(x+y for x,y in zip(a,b))
def mul(a,k): return tuple(x*k for x in a)
def dot(a,b): return sum(x*y for x,y in zip(a,b))
def cross(a,b): return (a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])
def unit(a):
    n=math.sqrt(dot(a,a))
    return mul(a,1/n) if n>1e-12 else (0.,0.,0.)
def rgb(hexcode): return tuple(int(hexcode[i:i+2],16)/255 for i in (1,3,5))
def linear(v): return v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4

class Mesh:
    def __init__(self): self.faces=[]; self.features=[]
    def tri(self,a,b,c,mat):
        n=unit(cross(sub(b,a),sub(c,a)))
        if dot(n,n)>.5: self.faces.append((mat,a,b,c,n))
    def quad(self,a,b,c,d,mat): self.tri(a,b,c,mat); self.tri(a,c,d,mat)
    def loft(self, sections, mats, sides=12, cap=True):
        # sections: (center x,y,z; lateral and depth radii); varying profiles make
        # facets, chamfers, tapered ornamental forms, not stacked primitive cubes.
        rings=[]
        for x,y,z,rx,rz in sections:
            rings.append([(x+rx*math.cos(TAU*i/sides),y,z+rz*math.sin(TAU*i/sides)) for i in range(sides)])
        for j in range(len(rings)-1):
            for i in range(sides):
                k=(i+1)%sides
                m=mats[j] if isinstance(mats[j],str) else mats[j][i%len(mats[j])]
                self.quad(rings[j][i],rings[j+1][i],rings[j+1][k],rings[j][k],m)
        if cap:
            for i in range(sides):
                k=(i+1)%sides
                self.tri(sections[0][:3],rings[0][i],rings[0][k],mats[0] if isinstance(mats[0],str) else mats[0][0])
                self.tri(sections[-1][:3],rings[-1][k],rings[-1][i],mats[-1] if isinstance(mats[-1],str) else mats[-1][0])
    def pipe(self,points,radii,mat,sides=8):
        rings=[]
        for i,p in enumerate(points):
            d=unit(sub(points[min(i+1,len(points)-1)],points[max(i-1,0)]))
            ref=(0,0,1) if abs(dot(d,(0,0,1)))<.9 else (1,0,0)
            u=unit(cross(d,ref)); v=cross(d,u)
            rings.append([add(p,add(mul(u,radii[i]*math.cos(TAU*k/sides)),mul(v,radii[i]*math.sin(TAU*k/sides)))) for k in range(sides)])
        for j in range(len(rings)-1):
            for i in range(sides):
                k=(i+1)%sides
                self.quad(rings[j][i],rings[j][k],rings[j+1][k],rings[j+1][i],mat)
        for i in range(sides):
            k=(i+1)%sides
            self.tri(points[0],rings[0][k],rings[0][i],mat)
            self.tri(points[-1],rings[-1][i],rings[-1][k],mat)
    def bead(self,x,y,z,r,mat="bronze",long=1.0):
        self.loft([(x,y-r*long,z,0,0),(x,y,z,r,r),(x,y+r*long,z,0,0)],[mat,mat],8)
    def grip(self,lower,upper,r=.034):
        self.features += ["grip_wrapped","bronze_collars"]
        self.loft([(0,lower,0,r*.86,r*.86),(0,lower+.025,0,r,r),(0,upper-.025,0,r,r),(0,upper,0,r*.84,r*.84)],["bronze","leather","bronze"],12)
        turns=8; pts=[]
        for i in range(turns*12+1):
            a=TAU*i/12; y=lower+.04+(upper-lower-.08)*i/(turns*12)
            pts.append((r*math.cos(a),y,r*math.sin(a)))
        self.pipe(pts,[r*.13]*len(pts),"wood",5)
    def bands(self,ys,r):
        for y in ys:
            self.loft([(0,y-.012,0,r*.9,r*.9),(0,y-.007,0,r,r),(0,y+.007,0,r,r),(0,y+.012,0,r*.9,r*.9)],["shadow","bronze","shadow"],10)
    def blade(self,sections):
        # Faceted ridged silhouette, rendered steel and bright bevel faces.
        self.features.append("faceted_steel")
        rings=[]
        for x,y,w,d in sections:
            # 6-point angular section: side rim, bevel and ridge.
            rings.append([(x-w,y,0),(x-w*.67,y,d*.68),(x,y,d),(x+w*.67,y,d*.68),(x+w,y,0),(x+w*.67,y,-d*.68),(x,y,-d),(x-w*.67,y,-d*.68)])
        mats=["edge","steel","steel","edge","edge","shadow","steel","edge"]
        for j in range(len(rings)-1):
            for i in range(8):
                k=(i+1)%8
                self.quad(rings[j][i],rings[j][k],rings[j+1][k],rings[j+1][i],mats[i])
        for i in range(8):
            k=(i+1)%8
            self.tri((sections[0][0],sections[0][1],0),rings[0][k],rings[0][i],"shadow")
            self.tri((sections[-1][0],sections[-1][1],0),rings[-1][i],rings[-1][k],"edge")
    def shaft(self,low,high):
        self.loft([(0,low,0,.028,.028),(0,low+.06,0,.032,.032),(0,high-.03,0,.027,.028),(0,high,0,.038,.038)],["bronze","wood","bronze"],10)
        self.grip(-.095,.15,.042)
        self.bands([low+.08,high-.12],.043)
    def guard(self,y,width):
        self.pipe([(-width,y+.04,0),(-width*.65,y+.005,0),(0,y,0),(width*.65,y+.005,0),(width,y+.04,0)],[.018,.038,.052,.038,.018],"bronze",9)
        self.bead(0,y,.042,.032,"crystal",1.4)
        self.features.append("inlaid_guard")
    def halo(self,y,r):
        pts=[(r*math.cos(TAU*i/16),y+r*math.sin(TAU*i/16),0) for i in range(17)]
        self.pipe(pts,[r*.12]*len(pts),"bronze",8)
        self.bead(0,y,0,r*.47,"crystal",1.35)
        for i in range(4):
            a=TAU*i/4
            self.bead(r*math.cos(a),y+r*math.sin(a),0,r*.21,"shadow")
        self.features += ["open_runic_crown","faceted_crystal"]
    def bounds(self):
        vs=[p for _,a,b,c,_ in self.faces for p in (a,b,c)]
        return [[round(min(p[i] for p in vs),6) for i in range(3)],[round(max(p[i] for p in vs),6) for i in range(3)]]

ART_HASHES = {'base_amuleto': '90707c456dcb265c503fd4672431a9248ec997bf23c48e8786b4f7aae6dcaf76', 'base_anillo': 'a983dde2a1c60b153a359b36a685396e7e8778733eacb308a75c71d22a101cd4', 'base_arco': 'e0817495239a26a9d3dbf5f78debd4e3371dd531cd3b98131b51b1bb20f20c9e', 'base_baculo': 'f4fdc0b954299b7cbe61102d79f4216a882b34a485a5a1d9549c8295d2d45b43', 'base_botas': 'dbc6446b0c10b6c21503f9f131eadf543f0e619374bbd202a402b8dd74b748ef', 'base_casco': '3059e7ee7c9750bfc75f87f1795cf4eeee2e43a308cca1ebc528c0f8a42f6c15', 'base_daga': '8e1bb907b0ba8b4a78d8cd9a44dda0c2db71aadfaba4b0aebf2fcee483f6bcee', 'base_garras': '66686a09e2f377608b5e12ad20b39bea0c765f892e53f57fc75f3dfe571aaa3f', 'base_guadana': '18e839464e6c02abf84aba70cac0b2df6183f4b846674f2ce9f0b1bb6842c8da', 'base_guantes': 'bf5cf554658035ab404ac0ed9f7827feb74346c2a8d4b14855d7bbb8f0f6ad20', 'base_hacha': 'e3e7a7fe018a5f91e957d1f521ba2855db45f7b4ffa6e8be9bb195166e994cab', 'base_mandoble': 'b45ddb17a44cdc5b38db825fb57e8b371061e357d0f255eadf80e797d2d57e42', 'base_martillo': 'dcee460d5a83f7c06bd610428ecb91bc831a5e41ea90b36a35b8cecd16c47b04', 'base_maza': '4406feac05287b74e700c2cc032bce3db253927ed3236d9dbe2bc0847011e8bc', 'base_nudillos': 'b9996df10484334766b2b2a4ee8f2593c5a158c896cc419b05ecca4f0d1afc05', 'base_pecho': '84b59df9862ebec6eff275d974e46ae0d12ffed90188756a28239f8f02579769', 'base_varita': '6126da5f92d4dfeeb72d68d865c677196a9ac0d6444ba6def0f613aaa07867f8'}

WEAPONS = {
 "mandoble":("Mandoble Furia",["guerrero"]), "martillo":("Martillo Colosal",["guerrero"]),
 "hacha":("Hacha de Guerra",["guerrero","paladín"]), "maza":("Maza Sagrada",["paladín"]),
 "daga":("Daga",["cazador","asesino"]), "garras":("Garras del Asesino",["asesino"]),
 "nudillos":("Guantes de Monje",["monje"]), "arco":("Arco Rúnico",["cazador"]),
 "baculo":("Báculo",["arcanista","nigromante"]), "guadana":("Guadaña",["arcanista","nigromante"]),
 "varita":("Varita Arcana",["arcanista","nigromante"]),
}

def weapon(key):
    m=Mesh()
    if key=="mandoble":
        m.grip(-.16,.15,.042); m.guard(.17,.20); m.bead(0,-.18,0,.069,"bronze",.7)
        m.blade([(0,.18,.10,.045),(0,.27,.145,.043),(0,.82,.11,.032),(0,1.18,.085,.027),(0,1.39,0,0)])
        for z in [-.038,.038]:
            m.pipe([(0,.27,z),(0,.82,z*.75),(0,1.12,z*.60)],[.009,.008,.004],"shadow",5)
            for j in range(3): m.bead(0,.31+j*.11,z*.97,.014,"bronze",1.9)
    elif key=="daga":
        m.grip(-.095,.075,.032); m.guard(.09,.10); m.bead(0,-.105,0,.045,"bronze",.7)
        m.blade([(0,.10,.060,.025),(.012,.23,.075,.023),(.025,.39,.048,.017),(.06,.54,0,0)])
    elif key=="martillo":
        m.shaft(-.22,.82)
        # Polygonal engraved head, dark core, bright faceted ends.
        m.loft([(0,.63,0,.20,.10),(0,.69,0,.27,.15),(0,.87,0,.27,.15),(0,.93,0,.20,.10)],["edge","steel","edge"],8)
        for x in [-.23,.23]:
            m.loft([(x,.67,0,.066,.15),(x,.71,0,.087,.17),(x,.85,0,.087,.17),(x,.90,0,.066,.15)],["bronze","shadow","bronze"],8)
        for z in [-.16,.16]:
            m.bead(0,.78,z,.073,"crystal",1.0)
            for x in [-.12,.12]: m.bead(x,.78,z*.97,.021,"bronze",1.4)
        m.features += ["octagonal_engraved_head","contrasting_end_caps"]
    elif key=="hacha":
        m.shaft(-.19,.82)
        m.blade([(0,.47,.055,.055),(.12,.48,.12,.052),(.235,.57,.175,.050),(.24,.72,.19,.045),(.15,.87,.13,.041),(0,.91,.055,.04)])
        m.loft([(0,.52,0,.075,.065),(0,.57,0,.10,.08),(0,.85,0,.10,.08),(0,.90,0,.07,.06)],["bronze","shadow","bronze"],8)
        m.bead(.05,.72,.086,.044,"crystal")
        m.pipe([(.13,.53,.045),(.26,.61,.046),(.28,.72,.045),(.20,.80,.04)],[.008,.01,.01,.008],"bronze",5)
        m.features.append("decorative_inlay")
    elif key=="maza":
        m.shaft(-.15,.66)
        m.loft([(0,.48,0,.065,.065),(0,.58,0,.135,.135),(0,.75,0,.13,.13),(0,.83,0,.08,.08),(0,.88,0,.04,.04)],["bronze","steel","steel","bronze"],10)
        for i in range(6):
            a=TAU*i/6; x=.12*math.cos(a); z=.12*math.sin(a)
            m.loft([(x*.7,.55,z*.7,.03,.03),(x,.64,z,.055,.055),(x,.77,z,.047,.047),(x*.6,.84,z*.6,0,0)],["bronze","edge","steel"],6)
        m.bead(0,.88,0,.04,"crystal",1.5); m.features.append("six_radial_flanges")
    elif key=="arco":
        # Decorative curved game silhouette; fixed string geometry, no mechanics.
        pts=[(-.04,-.70,0),(.055,-.60,0),(.18,-.39,0),(.24,-.17,0),(.26,0,0),(.24,.17,0),(.18,.39,0),(.055,.60,0),(-.04,.70,0)]
        pts=[(x-.26,y,z) for x,y,z in pts]
        m.pipe(pts,[.015,.034,.046,.046,.043,.046,.046,.034,.015],"wood",12)
        m.pipe([(x+.014,y,z+.023) for x,y,z in pts],[.01,.023,.024,.024,.02,.024,.024,.023,.01],"bronze",8)
        m.pipe([pts[0],pts[-1]],[.006,.006],"cord",6)
        m.grip(-.11,.11,.042)
        for y in [-.43,.43]:
            m.bead(-.09,y,.023,.049,"steel",1.35)
        m.bead(0,.16,.05,.041,"crystal",1.3)
        m.features += ["curved_laminated_silhouette","decorative_fixed_cord"]
    elif key=="baculo":
        m.shaft(-.88,.79); m.halo(1.06,.24)
        m.pipe([(-.14,.86,0),(-.17,.70,0),(0,.62,0),(.17,.70,0),(.14,.86,0)],[.022,.025,.04,.025,.022],"shadow",8)
    elif key=="varita":
        m.shaft(-.13,.37); m.halo(.49,.122); m.bead(0,-.15,0,.038,"bronze")
    elif key=="guadana":
        m.shaft(-.60,.85)
        m.blade([(.0,.77,.045,.042),(-.13,.93,.15,.043),(-.39,.99,.18,.035),(-.62,.91,.14,.026),(-.75,.77,.095,.018),(-.91,.60,0,0)])
        m.pipe([(0,.80,.035),(-.19,.95,.035),(-.44,.98,.03),(-.64,.88,.02)],[.026,.023,.016,.008],"bronze",8)
        m.bead(0,.85,.052,.055,"crystal",1.4)
    elif key in ("garras","nudillos"):
        m.loft([(0,-.115,0,.087,.06),(0,-.085,0,.099,.074),(0,.012,0,.104,.078),(0,.08,0,.108,.069),(0,.105,0,.09,.058)],["bronze","leather","shadow","bronze"],12)
        m.bead(0,-.02,.08,.033,"crystal")
        for j,x in enumerate([-.066,0,.066]):
            if key=="garras":
                m.blade([(x,.065,.023,.024),(x,.16,.028,.023),(x+.018,.26,.018,.015),(x+.055,.36-.026*abs(j-1),0,0)])
            else:
                m.loft([(x,.035,.052,.025,.022),(x,.075,.06,.036,.028),(x,.124,.06,.031,.025),(x,.135,.055,.023,.018)],["shadow","edge","bronze"],8)
        m.features += ["articulated_cuff_reference","three_raised_ornaments"]
    return m

ARMOR = {"casco":"Casco", "pecho":"Coraza", "guantes":"Guantes", "botas":"Botas"}
ALL_CLASSES=["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]

def armor(key):
    # Static display references, not rigged skins. +Z is front; pivot is local
    # center/bottom for display, not an attachment transform.
    m=Mesh()
    if key=="casco":
        # Dome ring and split cheek plates create recognizable helmet silhouette.
        m.loft([(0,-.11,0,.14,.146),(0,-.03,0,.168,.166),(0,.12,0,.17,.169),(0,.20,0,.145,.145),(0,.265,0,.083,.085),(0,.29,0,0,0)],["shadow","steel","steel","edge","steel"],20,False)
        # Separate visor bands, closed back and visible recessed eye band.
        m.loft([(0,-.006,.019,.168,.165),(0,.008,.019,.175,.17),(0,.075,.019,.175,.17),(0,.088,.019,.166,.16)],["bronze","shadow","edge"],16,False)
        for x in [-.103,.103]:
            m.loft([(x,-.17,.025,.035,.078),(x,-.105,.03,.052,.112),(x,-.03,.04,.057,.112),(x,.02,.034,.046,.095)],["edge","steel","shadow"],8)
            for i in range(3): m.bead(x,-.038-i*.036,.144,.012,"bronze")
        m.pipe([(0,-.13,.14),(0,.062,.185),(0,.16,.159),(0,.26,.079),(0,.29,0),(0,.25,-.095)],[.016,.018,.016,.014,.013,.014],"bronze",8)
        m.bead(0,.14,.16,.031,"crystal",1.15)
        for x in [-.086,.086]:
            m.pipe([(x-.047,.051,.171),(x+.047,.051,.171)],[.014,.014],"leather",6)
        m.features += ["faceted_dome","visor_and_cheekplates","crest_and_rivets"]
    elif key=="pecho":
        m.loft([(0,0,0,.22,.15),(0,.06,0,.26,.17),(0,.19,0,.29,.18),(0,.37,0,.36,.21),(0,.52,0,.36,.20),(0,.59,0,.23,.14)],["bronze","shadow","steel","steel","bronze"],16,False)
        for y,rx in [(.10,.247),(.17,.273),(.25,.30),(.34,.325)]:
            m.pipe([(-rx,y,.07),(-rx*.66,y+.015,.165),(0,y-.035,.218),(rx*.66,y+.015,.165),(rx,y,.07)],[.012,.016,.016,.016,.012],"edge",8)
        for sign in [-1,1]:
            x=sign*.37
            m.loft([(x,.32,0,.12,.16),(x,.41,0,.18,.195),(x,.54,0,.19,.18),(x,.62,0,.12,.11),(x,.65,0,.055,.06)],["shadow","steel","edge","bronze"],12)
            for i in range(3):
                m.bead(x+sign*.03,.40+i*.067,.17,.018,"bronze")
            m.pipe([(sign*.16,.5,.17),(sign*.23,.37,.20),(sign*.19,.23,.204)],[.021,.018,.015],"bronze",8)
        m.bead(0,.43,.218,.071,"bronze",1.25)
        m.bead(0,.43,.275,.038,"crystal",1.1)
        m.features += ["layered_breastplate","sculpted_pauldron_pair","central_inlay"]
    elif key=="guantes":
        for sign in [-1,1]:
            x=sign*.145
            m.loft([(x,0,0,.089,.077),(x,.025,0,.094,.078),(x,.15,0,.078,.066),(x,.22,0,.093,.061),(x,.26,0,.085,.056)],["bronze","leather","shadow","steel"],12)
            for j in range(4):
                fx=x+(j-1.5)*.043
                length=.125-abs(j-1.5)*.018
                m.loft([(fx,.22,0,.022,.035),(fx,.258,0,.025,.034),(fx,.30,0,.023,.032),(fx,.26+length,0,.017,.027)],["shadow","steel","leather"],8)
                m.bead(fx,.275,.034,.017,"bronze")
            m.pipe([(x-sign*.06,.15,0),(x-sign*.103,.186,0),(x-sign*.116,.24,0)],[.035,.032,.026],"leather",10)
            m.loft([(x,.065,.054,.077,.030),(x,.12,.058,.083,.035),(x,.19,.054,.073,.028)],["edge","steel"],10)
            m.bead(x,.134,.088,.024,"crystal")
            for i in range(3): m.bead(x+(i-1)*.044,.025,.074,.012,"bronze")
        m.features += ["paired_gauntlets","separate_finger_shells","wrist_plates"]
    elif key=="botas":
        for sign in [-1,1]:
            x=sign*.15
            m.loft([(x,.04,0,.092,.103),(x,.18,0,.096,.102),(x,.34,-.012,.099,.098),(x,.47,-.018,.116,.108),(x,.49,-.018,.106,.1)],["leather","shadow","leather","bronze"],12)
            m.loft([(x,0,.07,.115,.19),(x,.022,.07,.124,.20),(x,.045,.069,.122,.195),(x,.092,.07,.112,.187),(x,.15,.035,.10,.14)],["shadow","bronze","steel","edge"],14)
            for y in [.18,.25,.33,.405]:
                m.pipe([(x-.084,y,.044),(x-.045,y-.015,.095),(x,y-.025,.108),(x+.045,y-.015,.095),(x+.084,y,.044)],[.012,.015,.018,.015,.012],"steel",8)
            m.bead(x,.31,.104,.025,"crystal",1.25)
            for sx in [-1,1]:
                m.bead(x+sx*.08,.47,.066,.015,"bronze")
            for y,z in [(.08,.22),(.10,.175),(.12,.13)]:
                m.pipe([(x-.075,y,z),(x,y+.013,z+.022),(x+.075,y,z)],[.009,.012,.009],"shadow",6)
        m.features += ["paired_greaves","layered_shin_and_toe_plates","contrasting_soles"]
    return m

def glb(mesh,key):
    binbuf=bytearray(); views=[]; access=[]; primitives=[]; mats=[]
    def accessor(data,values,kind,component,target):
        while len(binbuf)%4: binbuf.append(0)
        offset=len(binbuf); binbuf.extend(data)
        views.append({"buffer":0,"byteOffset":offset,"byteLength":len(data),"target":target})
        row={"bufferView":len(views)-1,"componentType":component,"count":len(values),"type":kind}
        if kind=="VEC3" and target==34962:
            row.update(min=[min(p[i] for p in values) for i in range(3)],max=[max(p[i] for p in values) for i in range(3)])
        access.append(row); return len(access)-1
    for name,(color,metal,rough) in MATS.items():
        faces=[f for f in mesh.faces if f[0]==name]
        if not faces: continue
        vertices=[]; normals=[]; indices=[]; unique={}
        for _,a,b,c,n in faces:
            for p in (a,b,c):
                p=tuple(round(x,6) for x in p); n=tuple(round(x,6) for x in n); token=(p,n)
                if token not in unique:
                    unique[token]=len(vertices); vertices.append(p); normals.append(n)
                indices.append(unique[token])
        pos=accessor(b"".join(struct.pack("<3f",*p) for p in vertices),vertices,"VEC3",5126,34962)
        norm=accessor(b"".join(struct.pack("<3f",*n) for n in normals),normals,"VEC3",5126,34962)
        idx=accessor(struct.pack("<"+"H"*len(indices),*indices),indices,"SCALAR",5123,34963)
        material={"name":name,"pbrMetallicRoughness":{"baseColorFactor":[*[round(linear(v),6) for v in rgb(color)],1],"metallicFactor":metal,"roughnessFactor":rough},"doubleSided":True}
        if name=="crystal": material["emissiveFactor"]=[.035,.085,.095]
        primitives.append({"attributes":{"POSITION":pos,"NORMAL":norm},"indices":idx,"material":len(mats)})
        mats.append(material)
    obj={"asset":{"version":"2.0","generator":"Edran D original visual assets"},"scene":0,"scenes":[{"nodes":[0]}],"nodes":[{"name":key,"mesh":0}],"meshes":[{"name":key,"primitives":primitives}],"materials":mats,"buffers":[{"byteLength":len(binbuf)}],"bufferViews":views,"accessors":access}
    js=json.dumps(obj,ensure_ascii=False,separators=(",",":")).encode()
    js+=b" "*(-len(js)%4); binbuf.extend(b"\0"*(-len(binbuf)%4))
    return struct.pack("<4sII",b"glTF",2,12+8+len(js)+8+len(binbuf))+struct.pack("<I4s",len(js),b"JSON")+js+struct.pack("<I4s",len(binbuf),b"BIN\0")+binbuf

def png(path,w,h,rows):
    def chunk(k,data): return struct.pack(">I",len(data))+k+data+struct.pack(">I",zlib.crc32(k+data)&0xffffffff)
    path.write_bytes(b"\x89PNG\r\n\x1a\n"+chunk(b"IHDR",struct.pack(">IIBBBBB",w,h,8,2,0,0,0))+chunk(b"IDAT",zlib.compress(b"".join(b"\0"+bytes(row) for row in rows),9))+chunk(b"IEND",b""))

def preview(mesh,path):
    # Software rasterization of the actual triangles, not a simulated Godot screenshot.
    w=h=240; background=(22,30,39)
    image=bytearray(background*(w*h)); depth=[-1e9]*(w*h)
    yaw=.29; pitch=.09
    def transform(p):
        x,y,z=p; q=x*math.cos(yaw)+z*math.sin(yaw); r=-x*math.sin(yaw)+z*math.cos(yaw)
        return q,y*math.cos(pitch)-r*math.sin(pitch),y*math.sin(pitch)+r*math.cos(pitch)
    verts=[transform(p) for _,a,b,c,_ in mesh.faces for p in (a,b,c)]
    lo=[min(v[i] for v in verts) for i in range(2)]; hi=[max(v[i] for v in verts) for i in range(2)]
    scale=198/max(hi[0]-lo[0],hi[1]-lo[1])
    def screen(p):
        x,y,z=transform(p)
        return (120+(x-(lo[0]+hi[0])/2)*scale,120-(y-(lo[1]+hi[1])/2)*scale,z)
    light=unit((-.45,.8,1.0))
    for mat,a,b,c,n in mesh.faces:
        p,q,r=map(screen,(a,b,c)); denom=(q[1]-r[1])*(p[0]-r[0])+(r[0]-q[0])*(p[1]-r[1])
        if abs(denom)<1e-8: continue
        illumination=.44+.56*max(0,dot(transform(n),light))
        col=tuple(int(min(255,v*255*illumination+10)) for v in rgb(MATS[mat][0]))
        for y in range(max(0,int(min(p[1],q[1],r[1]))),min(h,int(max(p[1],q[1],r[1]))+1)):
            for x in range(max(0,int(min(p[0],q[0],r[0]))),min(w,int(max(p[0],q[0],r[0]))+1)):
                u=((q[1]-r[1])*(x+.5-r[0])+(r[0]-q[0])*(y+.5-r[1]))/denom
                v=((r[1]-p[1])*(x+.5-r[0])+(p[0]-r[0])*(y+.5-r[1]))/denom
                k=1-u-v
                if min(u,v,k)<0: continue
                z=u*p[2]+v*q[2]+k*r[2]; i=y*w+x
                if z>depth[i]: depth[i]=z; image[3*i:3*i+3]=bytes(col)
    png(path,w,h,[image[i*w*3:(i+1)*w*3] for i in range(h)])

def generate(group):
    root=OUT/group; root.mkdir(parents=True,exist_ok=True)
    previews=root/"previews"; previews.mkdir(exist_ok=True)
    record={}
    items=WEAPONS if group=="weapons" else {k:(v,ALL_CLASSES) for k,v in ARMOR.items()}
    for key,(name,classes) in items.items():
        model=weapon(key) if group=="weapons" else armor(key); payload=glb(model,key); path=root/(key+".glb"); path.write_bytes(payload)
        img=previews/(key+".png"); preview(model,img)
        record[key]={"baseId":key,"slot":"arma" if group=="weapons" else key,"name":name,"classes":classes,"path":f"{group}/{key}.glb","preview":f"{group}/previews/{key}.png","sha256":hashlib.sha256(payload).hexdigest(),"previewSha256":hashlib.sha256(img.read_bytes()).hexdigest(),"triangles":len(model.faces),"materialCount":len(set(f[0] for f in model.faces)),"bounds":model.bounds(),"pivot":[0,0,0],"features":sorted(set(model.features)),"artSha256":ART_HASHES["base_"+key]}
    manifest={"schema":"edran-equipment-3d-1","provenance":"Original fantasy game geometry by D; Edran 039A art palette and base identities; no external geometry or art.","lootVersion":"2.0-007D.1","artRef":"57cd9accd9d088b21766d6256cc950b6870b4cd6","runtimeCatalogRef":"118acc7e3297dbc3b3445912e39a725c868490f5","axes":"Y up, Z face, pivot at grip; game presentation units only" if group=="weapons" else "Y up, Z face, display origin; no fitted rig","models":record}
    (root/"manifest.json").write_text(json.dumps(manifest,ensure_ascii=False,indent=2)+"\n",encoding="utf-8")
    print(group,len(record),sum(v["triangles"] for v in record.values()),"triangles")
if __name__=="__main__":
    p=argparse.ArgumentParser(); p.add_argument("--group",choices=["weapons","armor"],default="weapons"); generate(p.parse_args().group)
