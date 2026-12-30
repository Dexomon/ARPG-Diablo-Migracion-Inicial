"""Original civilian sculptures. Metres, Y up and Z forward, UV strip from the town kit."""
import importlib.util
from math import sin, cos, tau, hypot
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'assets/edran_lineages_c/kin.glb'
# Private copy of the wardrobe exporter so the two GLBs share their format.
spec = importlib.util.spec_from_file_location('kin_kit', ROOT/'tools/towns_c/wardrobe.py')
kit = importlib.util.module_from_spec(spec)
spec.loader.exec_module(kit)
S, H, C, T, A, L, G, W, I, R, F, J, B, E, P, M = range(16)
KIN = "orvel lethari sairen khorai avarim nethren demares gharok mavari drakhen durgan tharun zareth grivak vaelun kireth elyndar".split()


def branch(g, dye, p, q, w, tip, n=6):
    """Tapered, closed rod between arbitrary joints."""
    v = [b-a for a,b in zip(p,q)]
    d = [k/hypot(*v) for k in v]
    def cross(a,b):
        return [a[j-2]*b[j-1]-a[j-1]*b[j-2] for j in range(3)]
    x = cross(d, (0,0,1) if abs(d[2])<.9 else (0,1,0))
    x = [a/hypot(*x) for a in x]
    y = cross(d,x)
    def rim(origin,r):
        return [tuple(a+r*(cos(i*tau/n)*b+sin(i*tau/n)*c)
                      for a,b,c in zip(origin,x,y)) for i in range(n)]
    a,b = rim(p,w),rim(q,tip)
    for i in range(n):
        g.quad(dye,a[i-1],a[i],b[i],b[i-1])
        g.tri(dye,p,a[i],a[i-1])
        g.tri(dye,q,b[i-1],b[i])


def head(k, plain=False):
    if k=='tharun':
        # Surveyor. Retain the beard, brass and short hair of tharun-civil.
        g=kit.face(4)
        g.ring(H,[(.189,.156,.143,0,-.022),(.29,.169,.146),(.33,.108,.10)])
        for sign in [-1,1]:
            g.box(M,.137*sign,.157,.069,.043,.122,.073,-sign*.18)
            g.box(G,.103*sign,.252,.111,.087,.021,.02,sign*.21)
        return g
    g = kit.Piece()
    broad = k in ('orvel','gharok','durgan','nethren')
    beak = k in ('drakhen','zareth','vaelun','mavari')
    width = .176 if broad else .148
    jaw = .149 if broad else .087
    g.ring(S,[(.001,.068,.085,0,.037),(.047,jaw,.131,0,.024),
              (.143,width,.15),(.228,width*.98,.142),(.295,width*.72,.114),(.32,.056,.067)],12)
    if beak:
        l = dict(mavari=.20,drakhen=.288,zareth=.31,vaelun=.245)[k]
        g.ring(S,[(.02,.07,.081,0,.092),(.067,.113,l*.5,0,l*.5),
                  (.131,.09,l*.48,0,l*.49),(.175,.051,.064,0,.118)],8)
        g.egg(I,0,.122,l-.017,.056,.028,.026)
        g.box(I,0,.063,l-.005,.117,.009,.009)
    elif k!='kireth':
        g.ring(S,[(.08,.026,.019,0,.154),(.103,.038,.03,0,.166),(.18,.017,.012,0,.138)],6)
        g.box(R,0,.059,.149,.086,.011,.012)
    if broad or k in ('lethari','grivak'):
        g.ring(H,[(.194,width+.005,.146,0,-.025),(.272,width+.012,.148),(.34,.103,.114),(.354,.03,.066)])
        g.egg(H,0,.16,-.092,width,.142,.086)
    if k=='durgan' and not plain:
        g.ring(H,[(-.164,.032,.046,0,.169),(-.104,.092,.077,0,.157),
                  (.014,.164,.144,0,.072),(.097,.166,.154,0,.038)])
        g.box(G,0,-.086,.226,.132,.028,.023)
    return features(g, k, plain, beak)


def features(g, k, plain, beak):
    """Shared lineage anatomy, independent of the underlying skull sculpt."""
    for s in [-1,1]:
        def pt(x,y,z): return (x*s,y,z)
        def rod(m,p,q,w,t): branch(g,m,pt(*p),pt(*q),w,t)
        if k=='kireth':
            g.egg(I,*pt(.091,.166,.105),.079,.09,.061)
            for j in range(3):
                g.egg(J,*pt(.067+.022*j,.14+.018*j,.165),.013,.013,.009,5)
            rod(H,(.077,.26,0),(.124,.46,.044),.018,.01)
            rod(A,(.124,.46,.044),(.183,.516,.102),.014,.006)
            rod(H,(.107,.09,.114),(.043,.006,.217),.046,.006)
            continue
        eye = .082 if beak else .063
        glow = k in ('demares','lethari','drakhen','elyndar','mavari')
        g.egg(J if glow else W,*pt(eye,.156,.135),.036,.023,.014,6)
        g.egg(I,*pt(eye,.156,.15),.009 if beak else .013,.018,.008,5)
        g.box(H,eye*s,.192,.133,.084,.017,.025,.19*s)
        if k in ('orvel','durgan','nethren','gharok'):
            g.egg(S,*pt(.174,.131,0),.034,.049,.028)
            g.egg(G,*pt(.181,.078,0),.012,.023,.015,5)
        if k=='orvel':
            g.box(L,.115*s,.236,.106,.132,.052,.034,s*.5)
            g.egg(F,*pt(.063,.24,.145),.062,.054,.035)
            g.egg(A,*pt(.064,.24,.16),.045,.04,.038)
            rod(H,(.118,.116,.054),(.117,-.004,.118),.041,.021)
        elif k in ('lethari','grivak','vaelun','mavari'):
            apex = {'lethari':(.326,.36,-.061),'grivak':(.438,.205,-.014),
                    'vaelun':(.334,.251,.021),'mavari':(.151,.434,-.025)}[k]
            root = (.098,.242,0) if k=='mavari' else (.121,.144,.018)
            rod(S,root,apex,.089,.005)
            rod(H,(root[0],root[1],root[2]+.055),(apex[0]*.94,apex[1]*.93,apex[2]+.013),.048,.004)
            if k=='grivak':
                g.egg(G,*pt(.25,.13,.016),.018,.03,.015)
            if k=='mavari':
                g.egg(W,*pt(.044,.077,.182),.052,.037,.026,6)
                for j in range(3):
                    g.box(H,s*.112,.202+j*.033,.093,.024,.017,.053,-.43*s)
            if k=='vaelun' and not plain:
                rod(L,(.083,.255,0),(.17,.472,-.03),.04,.028)
                rod(L,(.17,.472,-.03),(.29,.604,-.065),.03,.005)
                rod(L,(.17,.472,-.03),(.13,.59,.026),.024,.004)
                rod(L,(.21,.513,-.044),(.28,.473,.02),.016,.004)
        elif k in ('sairen','avarim'):
            for j in range(4):
                x,y,z = (.211+.018*j,.054+.08*j,-.108) if k=='sairen' else (.249+.029*j,.199+.077*j,-.092)
                rod(H if j%2 else A,(.114,.111+j*.034,0),(x,y,z),.044,.007)
            if k=='sairen':
                for j in range(3):
                    g.egg(W,*pt(.121,.085+j*.019,.088),.009,.008,.009,5)
        elif k=='khorai':
            for j in range(4):
                g.egg(H,*pt(.127,.069+j*.066,.079),.046,.048,.054,6)
                g.box(G,.13*s,.076+j*.066,.131,.025,.018,.01,s*.48)
        elif k=='nethren':
            for j in range(4):
                g.egg(H,*pt(.144-j*.021,.141-j*.044,.079+j*.03),.055,.089,.052)
            g.egg(W,*pt(.129,.278,-.008),.074,.067,.069)
        elif k in ('demares','drakhen'):
            horn = G if k=='demares' else W
            rod(horn,(.104,.229,-.042),(.212,.345,-.105),.074,.042)
            rod(horn,(.212,.345,-.105),(.223,.478,-.162),.044,.004)
            if k=='drakhen':
                for j in range(3):
                    rod(H,(.107,.08+j*.05,.002),(.262,.066+j*.087,-.07),.046,.003)
        elif k=='gharok':
            rod(W,(.084,.039,.148),(.109,.154,.219),.032,.005)
            g.box(I,.119*s,.252,.084,.025,.096,.083,s*.22)
        elif k=='zareth':
            for j in range(3):
                g.egg(H,*pt(.126,.104+j*.029,.079),.043,.024,.043,5)
        elif k=='elyndar':
            for j in range(4):
                rod(H if j%2 else A,(.091,.133+.026*j,-.014),
                    (.333-j*.068,.238+j*.085,-.104),.069,.004)
            rod(H,(.085,.139,.103),(.043,.024,.143),.028,.006)
    if k in ('zareth','khorai','sairen','drakhen','elyndar'):
        for j in range(5):
            branch(g,H if j%2 else A,(0,.257,.068-j*.043),
                   (0,.507-.024*j,.081-j*.072),.05,.004)
    if k in ('demares','avarim','lethari'):
        g.box(G,0,.24,.15,.068,.068,.024,.785)
        g.box(J,0,.24,.167,.041,.041,.016,.785)
    return g


def parts():
    for key in KIN:
        yield key+'Head',head(key)
    for key in ['vaelun','durgan']:
        yield key+'Plain',head(key,plain=True)
    g = kit.Piece()
    g.ring(L,[(-.98,.016,.016),(.867,.022,.022)],8)
    for i in range(12):
        g.band(G if i%3==0 else W,-.914+i*.149,.026,.026,.03)
    g.egg(G,0,.883,0,.053,.068,.053)
    g.box(G,0,.766,0,.249,.033,.05)
    yield 'tharunRod',g
    for key in ['mavari','drakhen','zareth']:
        g = kit.Piece()
        cat = key=='mavari'
        base = (0,0,0)
        for j in range(7):
            end = (.19*sin(j*.68),-.45*sin((j+1)*.4) if cat else -.085*(j+1),-.14*(j+1))
            r = .043 if cat else .128-j*.016
            branch(g,H if j%2 else S,base,end,r,r if cat else r-.013)
            if key=='drakhen':
                branch(g,A,end,(end[0],end[1]+r*1.49,end[2]-.095),r*.56,.003)
            base=end
        if cat:g.egg(H,*end,.061,.076,.058)
        yield key+'Tail',g
    for key in ('nethren','kireth','khorai','elyndar','drakhen','demares','avarim'):
        g = kit.Piece()
        for j in range(12):
            a=j*tau/12
            x,z=.219*sin(a),.158*cos(a)
            if key=='nethren':
                g.egg(H,x,.516,z,.091,.089,.078)
            else:
                branch(g,H if j%2 else A,(x,.502,z),(x*1.39,.362 if key!='avarim' else .625,z*1.48),.064,.009)
        yield key+'Mantle',g
    g=kit.Piece()
    for s in [-1,1]:
        g.ring(H,[(-.115,.041,.127),(-.045,.045,.118),(.02,.031,.067)],7,s*.041,.052)
    yield 'vaelunHoof',g


def build():
    kit.parts = parts
    return kit.build()


if __name__=='__main__':
    OUT.parent.mkdir(parents=True,exist_ok=True)
    OUT.write_bytes(build())
    print(len(list(parts())), 'meshes', OUT.stat().st_size, 'bytes')
