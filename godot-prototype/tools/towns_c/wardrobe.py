"""Edran. Make original rigid, swappable 3D parts. +Y up, +Z forward, metres."""
import json
import math
import struct
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT/'tools/arsenal_c'))
from mesh import Mesh
OUT = ROOT/'assets/edran_towns_c/wardrobe.glb'
# Atlas columns: complexion, hair, outer, trousers, lining, leather, brass,
# linen, ink, mouth, iron, enamel, shoes, seams, apron, silver.
SKIN, HAIR, COAT, LEG, TRIM, HIDE, GOLD, LINEN, INK, LIP, IRON, GEM, BOOT, SEAM, APRON, STEEL = range(16)


class Piece(Mesh):
    def ring(self, m, rows, n=10, x=0, z=0, phase=0):
        """Closed elliptic loft. Rows go from bottom to top, with optional offsets."""
        bands = []
        for y, w, d, *offset in rows:
            dx, dz = offset or (0, 0)
            angles = [(i+.5)*2*math.pi/n+phase for i in range(n)]
            bands.append([(x+dx+w*math.sin(a),y,z+dz+d*math.cos(a)) for a in angles])
        for a,b in zip(bands,bands[1:]):
            for i in range(n):
                self.quad(m,a[i-1],a[i],b[i],b[i-1])
        for i in range(2,n):
            self.tri(m,bands[0][0],bands[0][i],bands[0][i-1])
            self.tri(m,bands[-1][0],bands[-1][i-1],bands[-1][i])

    def egg(self,m,x,y,z,w,h,d,n=8):
        self.ring(m,[(y+h*v,w*r,d*r) for v,r in [(-1,.25),(-.64,.78),(.07,1),(.72,.72),(1,.28)]],n,x,z)

    def box(self,m,x,y,z,w,h,d,turn=0):
        a,b = math.cos(turn),math.sin(turn)
        def pt(i,j,k):
            return (x+a*i*w/2-b*j*h/2,y+b*i*w/2+a*j*h/2,z+k*d/2)
        for sign in (-1,1):
            for axis in range(3):
                def point(u,v):
                    p=[sign,u,v*sign]
                    return pt(*(p[-axis:]+p[:-axis]))
                self.quad(m,point(-1,-1),point(1,-1),point(1,1),point(-1,1))

    def band(self,m,y,w,d,h=.022,n=10):
        self.ring(m,[(y,w,d),(y+h,w,d)],n)


def face(i):
    g=Piece()
    jaw=[.119,.134,.100,.110,.125,.095][i]
    nose=[.161,.175,.168,.159,.180,.166][i]
    g.ring(SKIN,[(.002,.065,.071,0,.045),(.043,jaw,.12,0,.016),
                 (.135,.153,.147),(.216,.152,.136),(.281,.113,.114),(.303,.052,.064)],12)
    g.ring(SKIN,[(.085,.022,.014,0,.144),(.106,.027,.022,0,nose-.018),(.175,.012,.011,0,.133)],6)
    g.box(LIP,0,.061,.141,.062,.009,.009)
    for s in (-1,1):
        g.egg(SKIN,s*.15,.12,-.012,.022,.047,.025,6)
        g.box(LINEN,s*.059,.14,.136,.043,.018,.008)
        g.box(INK,s*.057,.141,.143,.021,.023,.009)
        g.box(HAIR,s*.062,.169,.14,.075,.016,.014,s*(.19 if i%2 else .04))
        if i in (2,4): g.egg(GOLD,s*.159,.077,.005,.014,.021,.014,5)
    if i in (1,4):
        g.ring(HAIR,[(-.053 if i==1 else -.109,.048,.061,0,.075),
                     (.044,.144,.133,0,.017),(.094,.149,.138)],10)
        for s in (-1,1): g.box(HAIR,.038*s,.076,.15,.084,.023,.024,-s*.21)
    if i==3:
        g.box(IRON,.06,.14,.148,.069,.065,.009)
        g.box(GEM,.06,.14,.155,.047,.045,.01)
        g.box(GOLD,.105,.128,.135,.019,.05,.02)
    return g


def haircut(i):
    g=Piece()
    for s in (-1,1):
        g.box(HAIR,s*.14,.176,.019,.035,.121,.096,-.1*s)
    if i!=0:
        g.ring(HAIR,[(.195,.16,.151),(.267,.157,.142),(.32,.093,.103),(.328,.032,.054)])
        g.egg(HAIR,0,.156,-.087,.158,.129,.086)
    else: # close cropped at the sides
        g.egg(HAIR,0,.173,-.095,.148,.09,.069)
    if i in (1,2,3):
        for s in [-1,1]:
            g.box(HAIR,s*.077,.237,.122,.122,.064,.055,s*.19)
        if i==2:
            g.egg(HAIR,0,.317,-.105,.104,.093,.105)
            g.box(GOLD,0,.32,-.112,.26,.016,.017,.32)
        if i==3:
            for j in range(6):
                g.egg(HAIR,.024*(-1)**j,.11-.069*j,-.167,.061,.066,.052,6)
            g.box(GOLD,0,-.174,-.17,.095,.036,.092)
    elif i==4: # felt
        g.band(HIDE,.22,.299,.285,.029,12)
        g.ring(COAT,[(.24,.179,.175),(.354,.146,.14),(.398,.096,.096)])
        g.band(TRIM,.245,.182,.177,.041)
        g.box(GOLD,-.075,.272,.158,.045,.046,.028,.76)
    elif i==5: # hood
        g.ring(COAT,[(.207,.19,.195),(.329,.176,.183),(.398,.076,.104,0,-.057)])
        g.band(TRIM,.201,.195,.198)
        for s in (-1,1):g.box(COAT,.161*s,.1,0,.058,.25,.232,.1*s)
        g.egg(COAT,0,.13,-.133,.171,.213,.112)
    elif i==6: # turban
        g.ring(TRIM,[(.196,.165,.166),(.255,.206,.201),(.324,.194,.191),(.386,.104,.104)],12)
        g.band(COAT,.262,.21,.203,.031,12)
        g.box(GOLD,0,.267,.206,.077,.077,.015,.785)
        g.box(GEM,0,.267,.22,.044,.044,.014,.785)
    elif i==7:
        g.band(LINEN,.21,.171,.164,.09)
        g.egg(LINEN,0,.352,-.021,.215,.126,.188)
    elif i==8:
        g.ring(IRON,[(.193,.183,.174),(.291,.173,.162),(.36,.11,.115),(.391,.035,.064)])
        g.band(GOLD,.193,.185,.18)
        g.box(STEEL,0,.271,.05,.041,.288,.251)
        for s in (-1,1):g.box(IRON,.162*s,.135,.053,.04,.166,.135,-.14*s)
    elif i==9:
        g.ring(COAT,[(.21,.174,.169),(.31,.176,.144),(.498,.045,.057)])
        g.band(GOLD,.214,.179,.177,.034)
        g.box(GOLD,0,.324,.145,.068,.068,.014,.785)
    return g


def body(i):
    g=Piece()
    g.ring(COAT,[(-.014,.175,.141),(.18,.158,.123),(.442,.211,.151),(.542,.192,.116),(.581,.10,.09)])
    g.band(SKIN,.531,.073,.081,.132)
    g.band(HIDE,.044,.185,.15,.076)
    g.band(SEAM,.111,.185,.152,.011)
    g.box(GOLD,0,.087,.15,.087,.064,.021)
    g.box(INK,0,.087,.165,.061,.038,.009)
    if i==1: # belt bag
        g.box(HIDE,-.163,.039,.099,.13,.149,.083,-.12)
        g.box(GOLD,-.163,.048,.147,.023,.026,.024)
    if i==2:
        g.box(TRIM,.151,.071,.12,.118,.082,.06,.32)
        g.box(LINEN,.16,.069,.155,.024,.072,.016,.32)
    return g


def top(i):
    g=Piece()
    if i in (0,1,3,4,6):
        for s in [-1,1]:
            g.box(TRIM,.078*s,.478,.117,.062,.259,.047,-s*.64)
        for y in [.181,.263,.345]:
            g.box(GOLD,0,y,.151,.029,.028,.016,.785)
    if i==1: # work apron
        g.box(APRON,0,.303,.165,.275,.347,.034)
        for s in [-1,1]:
            g.box(HIDE,.116*s,.487,.15,.041,.163,.044,-s*.23)
            g.box(GOLD,.115*s,.438,.19,.027,.027,.012)
        g.box(HIDE,0,.241,.191,.227,.11,.023)
    if i in (2,5):
        g.ring(IRON,[(.132,.172,.138),(.338,.212,.164),(.443,.226,.166),(.515,.19,.131)])
        for y,w,d in [(.15,.181,.146),(.223,.201,.158),(.44,.232,.175)]:
            g.band(STEEL,y,w,d,.021)
        g.box(GOLD,0,.356,.172,.101,.101,.021,.785)
        g.box(TRIM,0,.356,.187,.066,.066,.014,.785)
    if i in (3,4,5,6):
        g.ring(TRIM,[(.388,.274,.194),(.51,.26,.173),(.598,.111,.108)])
        g.band(GOLD,.387,.278,.197,.018)
        g.box(GOLD,.128,.46,.16,.07,.07,.027,.785)
        g.box(GEM,.128,.46,.18,.043,.043,.019,.785)
        if i in (4,5): # short travelling mantle
            g.box(COAT,0,.223,-.166,.443,.575,.061)
            g.box(GOLD,0,-.051,-.2,.455,.024,.018)
    if i==6:
        for s in [-1,1]:
            g.box(LINEN,s*.103,.259,.172,.085,.457,.024)
            g.box(GOLD,s*.103,.075,.193,.059,.061,.023,.785)
    return g


def arm(i):
    g=Piece()
    mat=[COAT,LINEN,IRON,TRIM][i]
    g.ring(mat,[(-.315,.067,.078),(-.16,.091,.094),(-.042,.101,.108),(.04,.074,.081),(.059,.041,.045)],8)
    g.band(GOLD if i==2 else TRIM,-.283,.081,.089,.042,8)
    if i==2:
        g.ring(STEEL,[(-.086,.124,.126),(-.005,.12,.129),(.07,.056,.08)],8)
        g.band(GOLD,-.102,.128,.131,.023,8)
    return g


def wrist(i):
    g=Piece()
    mat=[COAT,SKIN,IRON,LINEN][i]
    g.ring(mat,[(-.242,.054,.058),(-.081,.071,.076),(.019,.064,.068)],8)
    g.band(HIDE,-.257,.061,.066,.076,8)
    g.band(GOLD if i in [2,3] else SEAM,-.224,.063,.068,.018,8)
    g.egg(SKIN if i!=2 else HIDE,0,-.307,.018,.058,.084,.072,7)
    g.box(SKIN if i!=2 else HIDE,0,-.288,.077,.062,.063,.048)
    return g


def lower(i):
    g=Piece()
    hem=[-.12,-.265,-.274,-.185,-.332,-.226][i]
    mat=[LEG,COAT,APRON,IRON,TRIM,COAT][i]
    g.ring(mat,[(hem,.24,.185),(-.078,.204,.158),(.047,.18,.145)])
    g.band(GOLD if i in (1,3,4) else HIDE,hem,.246,.19,.02)
    if i==2:g.box(HIDE,0,-.115,.174,.27,.32,.029)
    if i in (1,4,5):
        g.box(COAT,0,hem*.5,.18,.144,-hem,.026)
        g.box(GOLD,0,hem+.063,.198,.06,.06,.02,.785)
    if i==3:
        for x in [-.132,0,.132]:g.box(STEEL,x,-.088,.147-abs(x)*.19,.109,.186,.05,x*.92)
    return g


def leg(i):
    g=Piece()
    width=[.091,.107,.098][i]
    g.ring(LEG,[(-.404,.068,.079),(-.299,width,.092),(-.113,width,.11),(.03,.086,.094)],8)
    if i==1:g.band(HIDE,-.348,.095,.092,.057,8)
    if i==2:g.box(IRON,0,-.357,.068,.144,.135,.076)
    return g


def calf(i):
    g=Piece()
    g.ring(LEG,[(-.367,.063,.063),(-.125,.083,.087),(.02,.07,.077)],8)
    if i:
        mat=[LEG,BOOT,IRON,LINEN][i]
        g.ring(mat,[(-.35,.076,.08),(-.145,.09,.097),(-.085,.09,.094)],8)
        for y in ([-.32,-.255,-.19,-.123] if i==3 else [-.291,-.1]):
            g.band(GOLD if i==2 else HIDE,y,.094,.1,.031,8)
    return g


def shoe(i):
    g=Piece()
    d=[.132,.151,.138,.166][i]
    g.ring(INK,[(-.12,.089,d),(-.088,.09,d)],8,0,.056)
    g.ring(BOOT,[(-.088,.091,d),(-.031,.089,d*.95),(.065,.069,.071,0,-.051)],8,0,.056)
    if i==1:g.box(HIDE,0,-.004,.111,.167,.035,.055)
    elif i==2:g.box(STEEL,0,-.056,.149,.139,.08,.081)
    elif i==3:g.box(GOLD,0,.011,.108,.052,.048,.019,.785)
    return g


def accessory(i):
    g=Piece()
    if i in (0,1,2,3): # small brooch, merchant chain, archive seal, solar wheel
        for s in (-1,1):
            g.box(GOLD,.067*s,.418,.198,.012,.227,.015,-.58*s)
        g.box(GOLD,0,.317,.197,.092,.092,.035,.785)
        g.box([GEM,TRIM,LINEN,GOLD][i],0,.317,.221,.064,.064,.023,.785)
        if i==3:
            for j in range(4):g.box(GOLD,0,.317,.223,.179,.015,.011,j*.785)
    elif i in (4,5,6,7): # papers, book, apron with tools, leather harness
        g.box(HIDE,0,.323,.179,.068,.631,.036,.673)
        g.box(GOLD,0,.319,.201,.077,.084,.016,.673)
        if i==4:
            for x in [-.116,-.061]:
                g.box(LINEN,x,.214,.21,.051,.254,.055,-.156)
                g.box(TRIM,x,.214,.243,.059,.036,.021,-.156)
        elif i==5:
            g.box(TRIM,-.09,.18,.192,.215,.272,.044,-.16)
            g.box(GOLD,-.09,.18,.227,.06,.06,.033,.63)
            g.box(LINEN,-.19,.204,.213,.019,.262,.028,-.16)
        elif i==6:
            for x in [-.075,0,.075]:
                g.box(IRON,x,.295,.208,.024,.124,.024,-x*3)
                g.box(STEEL,x,.359,.208,.03,.03,.032,-x*3)
            g.box(HIDE,0,.24,.228,.225,.069,.033)
    if i in (8,9): # pack or small cask
        for s in [-1,1]:g.box(HIDE,.135*s,.387,.165,.035,.374,.042,s*.17)
        if i==8:
            g.box(HIDE,0,.33,-.231,.402,.393,.231)
            g.box(TRIM,0,.522,-.248,.475,.139,.219)
        else:
            g.ring(APRON,[(.116,.147,.135),(.32,.18,.164),(.524,.147,.135)],10,0,-.31)
            for y in [.17,.44]:g.ring(IRON,[(y,.17,.16),(y+.026,.17,.16)],10,0,-.31)
    return g


def parts():
    for func,count in ((face,6),(haircut,10),(body,3),(top,7),(lower,6),(arm,4),
                       (wrist,4),(leg,3),(calf,4),(shoe,4),(accessory,10)):
        for i in range(count):
            yield func.__name__+str(i),func(i)


def build():
    """One surface per part. UV centres address the same sixteen swatches on every rig."""
    buf=bytearray()
    doc=dict(asset=dict(version='2.0',generator='Edran 076C'),scene=0,scenes=[dict(nodes=[0])],
             nodes=[dict(name='Wardrobe',children=[])],meshes=[],accessors=[],bufferViews=[])
    def attribute(rows,size):
        start=len(buf)
        for row in rows:
            buf.extend(struct.pack('<'+'f'*size,*row))
        doc['bufferViews'].append(dict(buffer=0,byteOffset=start,byteLength=len(buf)-start,target=34962))
        doc['accessors'].append(dict(bufferView=len(doc['bufferViews'])-1,componentType=5126,
            count=len(rows),type='VEC'+str(size),min=list(map(min,zip(*rows))),max=list(map(max,zip(*rows)))))
        return len(doc['accessors'])-1
    for key,g in parts():
        pts,normals,uv = zip(*[(p,n,((m+.5)/16,.5)) for m,vertices in g.faces.items() for p,n in vertices])
        props=dict(POSITION=attribute(pts,3),NORMAL=attribute(normals,3),TEXCOORD_0=attribute(uv,2))
        doc['nodes'][0]['children'].append(len(doc['nodes']))
        doc['nodes'].append(dict(name=key,mesh=len(doc['meshes'])))
        doc['meshes'].append(dict(name=key,primitives=[dict(attributes=props)]))
    doc['buffers']=[dict(byteLength=len(buf))]
    desc=json.dumps(doc,separators=(',',':')).encode()
    desc+=b' '*(-len(desc)%4)
    return (struct.pack('<4sIIII',b'glTF',2,28+len(desc)+len(buf),len(desc),0x4e4f534a)
            +desc+struct.pack('<I4s',len(buf),b'BIN\0')+buf)


if __name__=='__main__':
    OUT.parent.mkdir(parents=True,exist_ok=True)
    OUT.write_bytes(build())
    print(OUT,len(list(parts())),OUT.stat().st_size)
