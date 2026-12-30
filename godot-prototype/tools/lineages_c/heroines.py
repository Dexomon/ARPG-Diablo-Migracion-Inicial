"""Original Edran meshes in metres. Same joints and 16-channel palette as wardrobe."""
import importlib.util
from pathlib import Path
from math import sin, cos, tau

HERE = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location('kin', HERE / 'forge.py')
kin = importlib.util.module_from_spec(spec)
spec.loader.exec_module(kin)
kit = kin.kit
OUT = kin.OUT.with_name('heroines.glb')
S, H, C, T, A, L, G, W, I, R, F, J, B, E, P, M = range(16)
# cheek, chin, temple, reach of muzzle, hair / crown construction (millimetres).
FORMS = {
    'human':   (146, 88, 143,   0, 'cut'),
    'orvel':   (166,109, 159,   0, 'coils'),
    'lethari': (144, 75, 141,   0, 'veil'),
    'sairen':  (150, 84, 148,   0, 'fins'),
    'khorai':  (158, 99, 151,   0, 'scutes'),
    'avarim':  (143, 82, 142,   0, 'quills'),
    'nethren': (166,106, 164,   0, 'mane'),
    'demares': (149, 79, 147,   0, 'veil'),
    'gharok':  (173,118, 163,   0, 'braids'),
    'mavari':  (151, 86, 144, 205, 'tufts'),
    'drakhen': (156,107, 148, 276, 'scutes'),
    'durgan':  (172,112, 160,   0, 'coils'),
    'tharun':  (162,106, 156,   0, 'crest'),
    'zareth':  (145, 93, 141, 302, 'fins'),
    'grivak':  (157, 83, 159,   0, 'crest'),
    'vaelun':  (140, 85, 140, 238, 'mane'),
    'kireth':  (149, 78, 146,   0, 'shell'),
    'elyndar': (146, 79, 146,   0, 'leaves'),
}
CLASSES = ('guerrero','cazador','arcanista','paladin','asesino','nigromante','monje')


def face(key, variant):
    g = kit.Piece()
    cheek, chin, temple, muzzle, style = FORMS[key]
    w, jaw, brow, length = [v*.001 for v in (cheek,chin,temple,muzzle)]
    if key=='human':
        jaw = [.086,.102,.077,.09,.096,.071][variant]
        w = [.146,.151,.144,.148,.15,.14][variant]
    elif variant:
        jaw -= .013
        w -= .006
    # Jaw, cheekbone, brow and crown are separate lofts from the citizen head.
    g.ring(S,[(.004,.052,.063,0,.05),(.039,jaw,.115,0,.021),
              (.109,w,.143,0,.005),(.164,w*.985,.145),(.218,brow,.14),
              (.282,brow*.78,.118),(.305,.07,.074)],14)
    if length:
        g.ring(S,[(.022,.061,.082,0,.088),(.058,jaw,length*.5,0,length*.5),
                  (.118,.086,length*.47,0,length*.49),(.161,.054,.064,0,.111)],10)
        g.egg(I,0,.113,length-.016,.043,.022,.02)
        g.box(I,0,.061,length-.006,.092,.007,.011)
    elif key!='kireth':
        g.ring(S,[(.084,.02,.012,0,.145),(.098,.026,.021,0,.158),
                  (.164,.011,.012,0,.136)],7)
        for s in (-1,1):
            g.box(R,.016*s,.062,.146,.038,.009,.012,s*.09)
        g.egg(R,0,.054,.145,.024,.006,.007,6)
    if key=='human' or key=='tharun':
        for s in (-1,1):
            g.egg(S,w*s,.12,0,.024,.046,.023,6)
            g.egg(W,s*.057,.144,.137,.032,.014,.008)
            g.egg(I,s*.055,.144,.144,.012,.014,.007,6)
            g.box(I,s*.064,.155,.143,.061,.007,.01,.12*s)
            g.box(H,s*.06,.174,.137,.064,.012,.013,(.13+.035*variant)*s)
            if variant in (2,4) or key=='tharun':
                g.egg(G,s*w,.076,.007,.012,.026,.015,6)
            if variant in (1,4):
                g.box(A,.11*s,.103,.107,.044,.009,.013,s*.61)
        if variant==3:
            g.egg(G,.058,.144,.157,.041,.041,.01)
            g.egg(J,.058,.144,.163,.034,.034,.008)
        if key=='human': return g
    else:
        kin.features(g,key,variant==1,bool(length))
    if style in ('coils','braids','veil','mane','crest'):
        g.ring(H,[(.206,brow+.012,.155,0,-.014),(.28,brow+.009,.148),
                  (.343,.102,.103),(.357,.042,.05)])
        g.egg(H,0,.159,-.096,brow,.157,.084)
    for s in (-1,1):
        x = s*(w-.008)
        if style in ('coils','braids','veil','mane','crest'):
            count = 4 if style in ('coils','crest') else 6
            for j in range(count):
                spread = .033*sin(j*.84) if style=='coils' else .009*(-1)**j
                g.egg(H,x+s*spread,.224-j*.046,-.064+j*.013,.038,.047,.041,6)
            g.egg(G,x,.245-count*.046,-.064+count*.013,.039,.019,.042,6)
            if style=='coils':
                g.egg(H,x,.281,-.108,.078,.087,.078)
            if style=='crest':
                g.box(G,.117*s,.228,.1,.038,.102,.035,s*.57)
        elif style in ('fins','quills','leaves','tufts'):
            for j in range(3):
                kin.branch(g,H if j!=1 else A,(s*.11,.162+j*.034,-.06),
                           (s*(w+.062+j*.025),.102+j*.089,-.204-j*.024),.046,.003)
        elif style in ('shell','scutes'):
            for j in range(4):
                g.egg(H if j%2 else A,x,.122+j*.045,-.046-j*.011,.047,.061,.051,6)
        if variant and key!='vaelun':
            kin.branch(g,G,(s*.114,.097,.099),(s*.077,.07,.141),.01,.004)
    return g


def hair(i):
    if i>=4: return kit.haircut(i)
    g=kit.Piece()
    g.ring(H,[(.204,.153,.149),(.26,.156,.142),(.312,.11,.108),(.329,.046,.057)],12)
    g.egg(H,0,.175,-.102,.15,.123,.07)
    for s in (-1,1):
        g.box(H,s*.144,.179,.03,.03,.109,.084,-.12*s)
        if i==0: continue
        g.egg(H,s*.075,.24,.097,.08,.054,.058)
        kin.branch(g,H,(s*.128,.226,.072),(s*.146,.054,.038),.035,.012)
        if i==1: g.egg(H,s*.11,.132,-.081,.064,.105,.075)
        if i==3:
            for j in range(6):
                g.egg(H,s*(.134+.009*(-1)**j),.185-.049*j,-.099,.036,.043,.037)
            g.egg(G,s*.134,-.06,-.099,.038,.016,.039)
    if i==2:
        g.egg(H,0,.326,-.082,.097,.099,.101)
        g.box(G,0,.315,-.113,.262,.013,.018,.25)
    return g


# Heights are measured from the hip pivot in metres. Dress the cloth, plate,
# fastenings and straps on the same form. The spine and hand pivots stay put.
# (height, horizontal factor, front ease, depth factor)
FORM = (
    (-.075, 1.12, 0, 1.04),
    (.005, 1.10, 0, 1.03),
    (.082, .925, 0, .96),
    (.172, .875, 0, .95),
    (.247, .885, .005, .97),
    (.327, .955, .035, 1),
    (.393, .99, .052, 1),
    (.438, .98, .040, 1),
    (.518, .965, .005, 1),
    (.59, 1, 0, 1),
)


def fitted(point):
    x,y,z=point
    if y > FORM[-1][0] or z < -.21:
        return point
    for a,b in zip(FORM,FORM[1:]):
        if y<=b[0]:
            t=max(0,(y-a[0])/(b[0]-a[0]))
            width,front,depth=(u+(v-u)*t for u,v in zip(a[1:],b[1:]))
            # A single convex profile, blended away towards the side seams.
            ease=front*min(1,max(0,z/.135))*max(0,1-(x/.235)**2)
            return x*width,y,z*depth+ease
    return point


def tailor(mesh, transform=fitted):
    """Split long seams before shaping, then calculate fresh flat normals."""
    result=kit.Piece()

    def sew(mat,a,b,c):
        # Clip at common horizontal planes so adjacent faces share seam vertices.
        polygon=[a,b,c]
        if transform is fitted:
            for y, *_ in FORM:
                if not min(p[1] for p in polygon)<y<max(p[1] for p in polygon):
                    continue
                below,above=[],[]
                for i,q in enumerate(polygon):
                    p=polygon[i-1]
                    if min(p[1],q[1])<y<max(p[1],q[1]):
                        lo,hi=(p,q) if p[1]<q[1] else (q,p)
                        t=(y-lo[1])/(hi[1]-lo[1])
                        mid=(lo[0]+t*(hi[0]-lo[0]),y,lo[2]+t*(hi[2]-lo[2]))
                        below.append(mid)
                        above.append(mid)
                    if q[1]<=y: below.append(q)
                    if q[1]>=y: above.append(q)
                emit(mat,below)
                polygon=above
        emit(mat,polygon)

    def emit(mat,polygon):
        points=[transform(p) for p in polygon]
        for i in range(2,len(points)):
            result.tri(mat,points[0],points[i-1],points[i])

    for mat,vertices in mesh.faces.items():
        for offset in range(0,len(vertices),3):
            sew(mat,*(p for p,_ in vertices[offset:offset+3]))
    return result


def shoulder(point):
    x,y,z=point
    # Retain the elbow seam and the existing reach.
    weight=min(1,max(0,(y+.29)/.24))
    return x*(1-.12*weight),y-.012*weight,z*(1-.055*weight)


def hem(index):
    """Four flared cuts with a rounded hip, joined to the tunic at the waist."""
    g=kit.Piece()
    bottom={0:-.12,1:-.265,4:-.332,5:-.226}[index]
    cloth={0:T,1:C,4:A,5:C}[index]
    edge={0:.241,1:.256,4:.264,5:.248}[index]
    g.ring(cloth,[(bottom,edge,.188),(-.096,.235,.176,0,-.009),
                  (-.042,.228,.17,0,-.007),(.008,.211,.158),(.05,.187,.147)],12)
    g.band(G if index in (1,4) else L,bottom,edge+.004,.192,.019,12)
    if index:
        g.ring(C,[(bottom+.012,.078,.012,0,.185),(-.084,.081,.013,0,.161),
                  (.036,.058,.016,0,.143)],8)
        g.box(G,0,bottom+.054,.195,.046,.046,.016,.785)
    return g


def tunic(build):
    g=kit.Piece()
    waist=[.143,.151,.135][build]
    g.ring(C,[(-.038,.193,.151),(.068,.18,.144),(.178,waist,.119),
              (.281,.167,.134),(.337,.186,.153,0,.004),
              (.393,.196,.16,0,.008),(.438,.199,.153,0,.005),(.487,.204,.132),
              (.542,.173,.107),(.577,.096,.083)],12)
    g.band(S,.541,.069,.071,.12)
    g.band(L,.05,.185,.153,.062)
    g.band(G,.048,.186,.154,.009)
    g.band(G,.106,.184,.155,.009)
    g.box(G,0,.084,.155,.073,.052,.024)
    g.box(A,0,.084,.17,.043,.026,.012)
    return g


def sleeve(cls,armored):
    g=kit.Piece()
    metal = cls in ('guerrero','paladin')
    fabric = F if armored else (W if cls=='monje' else C)
    g.ring(fabric,[(-.31,.061,.068),(-.15,.072,.084),(-.059,.091,.101),
                   (.028,.082,.083),(.059,.047,.046)],10)
    g.band(G if armored else A,-.289,.069,.075,.029)
    if metal:
        for j in range(3 if armored else 2):
            y=-.152+j*.067
            r=.104+j*.009
            g.ring(F if armored else L,[(y,r,.122),(y+.062,r-.004,.114),(y+.091,.06,.077)])
            g.band(G if cls=='paladin' else M,y,r+.003,.125,.013)
        if cls=='paladin':
            g.box(G,0,-.048,.128,.064,.064,.015,.785)
    elif cls=='monje':
        for j in range(4): g.band(A if j==0 else W,-.246+.042*j,.081,.092,.024)
    elif cls in ('cazador','asesino'):
        for j in range(2):
            g.band(L if j else A,-.132+j*.072,.099,.111,.045)
        g.box(G,0,-.075,.112,.046,.047,.018,.785)
    else:
        g.ring(A,[(-.25,.116,.118),(-.129,.09,.103),(.028,.089,.084)])
        g.band(G if cls=='arcanista' else W,-.252,.118,.12,.02)
    return g


def coat(cls,i):
    g=kit.Piece()
    armor=i in (2,5)
    if armor:
        g.ring(F,[(.118,.171,.148),(.202,.165,.138),(.356,.209,.179),
                  (.44,.219,.183),(.505,.214,.143),(.553,.126,.112)],12)
        for y,w,d in [(.126,.177,.151),(.197,.17,.149),(.398,.22,.19)]:
            g.band(M,y,w,d,.015,12)
    if i in (3,4,5,6):
        g.ring(A,[(.432,.243,.193),(.51,.23,.162),(.598,.108,.106)])
        g.band(G,.429,.245,.196,.014)
    if i in (4,5):
        g.ring(C,[(-.073,.215,.031,0,-.185),(.335,.207,.042,0,-.157),
                  (.518,.168,.051,0,-.12)],10)
        g.box(A,0,-.064,-.216,.401,.026,.012)
    if i==6:
        for s in (-1,1):g.box(W,s*.123,.274,.165,.067,.381,.031,s*.06)
    # Each class keeps its insignia and construction when swapping chest armour.
    z=.203 if armor or i!=0 else .178
    line = G if armor else A
    if cls=='guerrero':
        for j in range(3):
            g.box(F if armor else L,0,.258+.07*j,z-.018,.274+j*.023,.063,.036)
            g.box(line,0,.237+.07*j,z+.005,.261+j*.023,.012,.012)
        for s in (-1,1):
            g.box(G,s*.106,.408,z,.054,.203,.025,-s*.44)
    elif cls=='cazador':
        g.box(L,0,.346,z-.01,.069,.446,.033,-.719)
        for j in range(3):
            g.box(G,.052+j*.025,.397+j*.028,z+.014,.054,.013,.016,-.719)
        g.box(L,-.118,.185,.129,.121,.13,.082,.12)
        g.box(G,-.118,.193,.174,.036,.037,.019,.785)
    elif cls=='arcanista':
        for s in (-1,1):
            kin.branch(g,line,(s*.14,.506,.128),(0,.315,z),.019,.012)
        for j in range(3):
            g.egg(G,0,.335-j*.062,z,.036-j*.005,.047-j*.006,.025,6)
            g.egg(J,0,.335-j*.062,z+.016,.023-j*.004,.032-j*.005,.018,6)
    elif cls=='paladin':
        for s in (-1,1):
            for j in range(3):
                g.box(G,s*(.117-.019*j),.43-.055*j,z,.15-j*.021,.041,.023,s*.51)
        g.box(G,0,.37,z,.082,.218,.031)
        g.box(A,0,.408,z+.017,.072,.072,.026,.785)
    elif cls=='asesino':
        g.band(C,.55,.144,.13,.062)
        for s in (-1,1):
            g.box(L,s*.005,.335,z+.008*s,.057,.421,.025,s*.79)
            g.box(M,s*.123,.214,z+.012,.05,.075,.018,s*.79)
        g.box(A,0,.331,z+.027,.061,.061,.021,.785)
    elif cls=='nigromante':
        for s in (-1,1):
            for j in range(4):
                kin.branch(g,W,(s*.018,.42-.057*j,z),(s*(.177-.021*j),.461-.056*j,.122),.021,.007)
        g.egg(J,0,.438,z,.035,.048,.027)
    else:
        for j in range(3):
            g.box(A if j==1 else W,0,.306+.059*j,.208,.041,.412,.019,.82)
        for j in range(7):
            a=j*tau/7
            g.egg(L,.069*sin(a),.409+.073*cos(a),.225,.02,.023,.021,6)
    return g


def parts():
    for key in FORMS:
        for i in range(6 if key=='human' else 2):
            yield key+'Face'+str(i),face(key,i)
    for i in range(4): yield 'cut'+str(i),hair(i)
    for i in range(3): yield 'tunic'+str(i),tailor(tunic(i))
    for i in (0,1,4,5): yield 'hem'+str(i),hem(i)
    for i in (0,1,2,3,4,5,7,8): yield 'detail'+str(i),tailor(kit.accessory(i))
    for cls in CLASSES:
        for i in range(2): yield cls+'Sleeve'+str(i),tailor(sleeve(cls,i),shoulder)
        for i in (0,2,3,4,5,6): yield cls+'Coat'+str(i),tailor(coat(cls,i))


def build():
    old=kit.parts
    try:
        kit.parts=parts
        return kit.build()
    finally:
        kit.parts=old


if __name__=='__main__':
    OUT.write_bytes(build())
    print(len(list(parts())), 'meshes', OUT.stat().st_size, 'bytes')
