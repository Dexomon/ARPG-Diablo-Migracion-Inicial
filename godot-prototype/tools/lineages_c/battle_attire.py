"""Original Edran adult battle costumes. Rigid joints and the existing UV strip."""
from pathlib import Path
import importlib.util
from math import cos, sin, tau

here=Path(__file__).resolve().parent
spec=importlib.util.spec_from_file_location('hero_forms',here/'heroines.py')
hero=importlib.util.module_from_spec(spec)
spec.loader.exec_module(hero)
kit=hero.kit
S,H,C,T,A,L,G,W,I,R,F,J,B,E,P,M=range(16)
OUT=hero.OUT.with_name('battle_attire.glb')
STYLES=('arena','sun')


def torso(sex,build,style):
    """Closed garment through the chest, sculpted collar and athletic waist."""
    g=kit.Piece()
    strong=sex=='m'
    waist=([.154,.17,.143] if strong else [.129,.139,.122])[build]
    hip=.198 if strong else .21
    shoulder=.246 if strong else .201
    breast=.229 if strong else .192
    front=.171 if strong else .181
    shift=.004 if strong else .031
    # Full midsection and continuous opaque chest panel share a seam.
    g.ring(S,[(.03,hip,.142),(.116,waist+.014,.128),(.20,waist,.117),
              (.255,waist+.018,.132),(.305,breast-.026,.138)],12)
    g.ring(C if style=='sun' else L,[
        (.278,breast-.034,.148),(.315,breast-.012,.161,0,shift*.6),
        (.39,breast,front,0,shift),(.445,breast+.002,front-.012,0,shift*.8),
        (.49,shoulder,.147,0,.006),(.517,shoulder-.012,.134)],12)
    g.ring(S,[(.511,shoulder-.016,.132),(.544,shoulder-.033,.114),
              (.582,.092,.083),(.65,.071,.072)],12)
    # Double piped girdle bridges the pre-existing skirt and trouser variants.
    g.ring(C if style=='arena' else A,[(.027,hip+.004,.154),(.069,hip,.15),
                                      (.133,waist+.019,.137)],12)
    for y,w,d in [(.039,hip+.009,.159),(.116,waist+.029,.146)]:
        g.band(G,y,w,d,.012,12)
    g.box(G,0,.082,.156,.066,.066,.024,.785)
    g.box(C,0,.082,.172,.039,.039,.015,.785)
    if strong:
        # Low relief facets in the gap between girdle and leather.
        for s in (-1,1):
            for j in range(2):
                g.egg(S,s*.043,.167+j*.074,.103,.045,.046,.03+j*.008,7)
    return g


def arm(sex,style,plate):
    g=kit.Piece()
    bulk=.116 if sex=='m' else .082
    g.ring(S,[(-.316,.066,.068),(-.237,.076,.078),(-.163,bulk*.88,bulk),
              (-.111,bulk*.93,bulk*.93),(-.059,bulk*.95,bulk*.91),
              (.01,bulk,bulk),(.065,bulk*.77,bulk*.73),(.089,.042,.051)],10)
    if sex=='m':
        g.egg(S,0,-.147,.052,.084,.109,.081)
    g.band(L if style=='arena' else A,-.267,.081,.09,.04)
    g.band(G,-.267,.083,.092,.012)
    if plate:
        g.ring(F,[(-.05,bulk+.018,bulk+.024),(.04,bulk+.015,bulk+.02),
                  (.093,bulk*.65,bulk*.75),(.11,.038,.038)])
        g.band(G,-.05,bulk+.021,bulk+.027,.016)
    elif style=='sun':
        for j in range(2):
            g.band(G,-.092+j*.036,bulk+.003,bulk+.008,.014)
    else:
        g.band(C,-.085,bulk+.004,bulk+.008,.05)
        g.box(G,0,-.057,bulk+.008,.032,.032,.014,.785)
    return g


def harness(sex,style,cls):
    """A fitted cuirass wrap or asymmetric sash, plus the seven class motifs."""
    g=kit.Piece()
    male=sex=='m'
    w=.23 if male else .193
    z=.184 if male else .222
    if style=='arena':
        for s in (-1,1):
            # Broad crossed leather over an opaque, short, sleeveless panel.
            hero.kin.branch(g,C,(s*.172,.555,.075),(s*.119,.497,.146),.046,.041)
            hero.kin.branch(g,C,(s*.119,.497,.146),(-s*.102,.299,.152),.042,.034)
            hero.kin.branch(g,A,(s*.134,.511,.141),(-s*.118,.305,.167),.016,.013)
            g.box(C,s*.126,.523,-.097,.075,.154,.076,s*.43)
        g.band(A,.277,w-.024,.158,.021,12)
        g.box(L,0,.398,z,.17,.142,.028,.785)
    else:
        g.ring(A,[(.454,w+.009,.173,0,z-.16),(.515,w+.023,.145),
                  (.572,.101,.099)],12)
        g.band(G,.566,.109,.105,.022)
        for j in range(3):
            g.box(W if j==1 else A,0,.349+j*.038,z-.006,.349,.029,.016,.284)
        # Asymmetrical scarf draped behind the shoulder.
        g.box(C,-.13,.349,-.16,.145,.411,.041,.17)
        g.box(G,-.095,.157,-.166,.148,.025,.048,.17)
    if male:
        # Low V-shaped ends of the crossed belts, above the waist.
        for s in (-1,1):
            hero.kin.branch(g,L,(s*.183,.338,.103),(0,.224,.147),.034,.023)
            hero.kin.branch(g,G,(s*.178,.335,.135),(0,.222,.169),.009,.007)
        g.box(F,0,.242,.177,.066,.066,.022,.785)
    # The class emblem sits at a common fastening point.
    y=.406
    z+=.031
    if cls=='guerrero':
        for s in (-1,1):
            g.box(F,s*.152,.535,.108,.065,.085,.042,s*.36)
            g.box(G,s*.152,.535,.132,.022,.034,.009,s*.36)
        for s in (-1,1):
            for j in range(3):
                g.box(M,s*.051,y+.043-j*.042,z,.124,.026,.02,s*.42)
    elif cls=='cazador':
        g.box(L,-.133,.16,.105,.099,.098,.063,.24)
        g.box(G,-.135,.17,.14,.031,.031,.014,.785)
        for s in (-1,1):
            hero.kin.branch(g,G,(0,y-.092,z),(s*.102,y+.077,z-.014),.013,.005)
            for j in range(3):
                g.box(A,s*(.039+j*.022),y-.015+j*.032,z,.058,.02,.017,s*1.05)
    elif cls=='arcanista':
        for s in (-1,1):
            g.box(A,.14*s,.1,.127,.052,.241,.034,-s*.21)
            g.egg(J,.161*s,-.009,.148,.017,.027,.013)
        for j in range(8):
            a=tau*j/8
            g.box(G,.078*sin(a),y+.078*cos(a),z,.015,.048,.015,-a)
        g.egg(J,0,y,z,.047,.059,.029)
    elif cls=='paladin':
        for s in (-1,1):
            for j in range(3):
                g.box(G,s*(.127+j*.029),.527+j*.014,.141,.037,.072,.024,-s*.52)
        for s in (-1,1):
            for j in range(3):g.box(G,s*(.087-.021*j),y+.044-j*.04,z,.109,.026,.014,s*.46)
        g.box(W,0,y,z,.048,.154,.029)
    elif cls=='asesino':
        g.band(I,.562,.108,.111,.059)
        g.band(A,.608,.112,.115,.012)
        for s in (-1,1):
            g.box(M,0,y,z+s*.008,.024,.207,.015,s*.69)
        g.box(R,0,y,z+.019,.056,.056,.018,.785)
    elif cls=='nigromante':
        for s in (-1,1):
            for j in range(3):
                x=s*(.125+.034*j)
                hero.kin.branch(g,W,(x,.511,.066),(x*1.31,.637-.027*j,.084),.027,.004)
        for s in (-1,1):
            for j in range(3):
                g.box(W,s*.058,y+.058-j*.051,z,.112-j*.022,.029,.022,s*.5)
        g.egg(J,0,y,z+.008,.029,.048,.021)
    else:
        for j in range(2):
            g.box(A,-.16+j*.05,.038,.148,.044,.246-j*.052,.023,.24)
        for j in range(10):
            a=tau*j/10
            g.egg(G,.073*cos(a),y+.073*sin(a),z,.019,.019,.019,5)
        g.box(W,0,y,z,.048,.048,.022,.785)
    return g


def clasp(amulet):
    g=kit.Piece()
    g.box(G,0,.286,.177,.043,.043,.014,.785)
    if amulet:
        hero.kin.branch(g,G,(0,.286,.181),(0,.219,.159),.007,.008)
        g.egg(J,0,.218,.159,.021,.031,.018)
    return g


class VesperPanel(kit.Piece):
    """Shape the opaque fabric and its applied ornaments together, before normals."""
    @staticmethod
    def fit(point):
        x,y,z=point
        if z<=.10 or not .285<y<.47:
            return point
        # Taper to zero at the seams. Keep the centre brooch on a flatter placket.
        side=max(0,1-((abs(x)-.068)/.094)**2)
        height=1-((y-.3775)/.0925)**2
        relief=(.010+.014*side)*height*min(1,(z-.10)/.058)
        return (x,y,z+relief)

    def tri(self,m,a,b,c):
        super().tri(m,self.fit(a),self.fit(b),self.fit(c))


def evening_body(build):
    """Off-shoulder bodice with a continuous opaque front and a lower back."""
    g=VesperPanel()
    waist=(.129,.141,.119)[build]
    g.ring(S,[(.031,.189,.147),(.107,.149,.129),(.178,waist,.109),
              (.271,.154,.131),(.32,.157,.141)],14)
    g.ring(A,[(.019,.204,.159),(.058,.193,.15),(.109,.158,.134)],14)
    g.band(G,.094,.172,.143,.013,14)
    g.box(G,0,.067,.165,.068,.068,.014,.785)
    g.box(J,0,.067,.175,.038,.038,.011,.785)

    def rim(y,w,d,z=0,drop=0):
        points=[]
        for i in range(20):
            a=tau*i/20
            x=w*sin(a)
            # The back edge dips between the shoulder blades. The front stays closed.
            edge=y-drop*(max(0,-cos(a))**2+.18*max(0,cos(a))**8)
            points.append((x,edge,z+d*cos(a)))
        return points

    def link(a,b,color):
        for i in range(len(a)):
            g.quad(color,a[i-1],a[i],b[i],b[i-1])

    rings=[rim(.234,.151,.137),rim(.255,.159,.143),
           rim(.303,.173,.162,.014),rim(.35,.19,.179,.025,.024),
           rim(.396,.195,.183,.032,.048),rim(.435,.195,.175,.029,.078),
           rim(.474,.192,.158,.024,.108),rim(.486,.194,.153,.02,.108),
           rim(.521,.208,.126,.005,.042),rim(.561,.159,.105),
           rim(.589,.083,.08),rim(.652,.067,.071)]
    for a,b,color in zip(rings,rings[1:],(G,A,C,C,C,C,G,S,S,S,S)):
        link(a,b,color)
    for i in range(2,20):
        g.tri(A,rings[0][0],rings[0][i],rings[0][i-1])
        g.tri(S,rings[-1][0],rings[-1][i-1],rings[-1][i])

    # High neck ribbon, two fine crossing straps and a drop along the back.
    g.band(I,.583,.089,.087,.026)
    g.band(G,.584,.092,.09,.007)
    for side in (-1,1):
        strap=[(.061*side,.586,-.068),(.045*side,.561,-.107),(0,.506,-.132),
               (-.066*side,.455,-.13),(-.119*side,.422,-.107)]
        for a,b in zip(strap,strap[1:]):
            hero.kin.branch(g,I,a,b,.012,.012)
        hero.kin.branch(g,A,(side*.139,.471,.134),(side*.082,.282,.147),.013,.016)
        hero.kin.branch(g,G,(side*.124,.47,.137),(side*.04,.414,.222),.008,.006)
    g.egg(G,0,.506,-.132,.025,.033,.015)
    g.egg(J,0,.501,-.147,.014,.023,.012)
    return g


def evening_skirt(index):
    """Split overdress, fitted opaque trousers remain on both animated legs."""
    g=kit.Piece()
    length={0:.276,1:.402,4:.473,5:.359}[index]
    g.ring(T,[(-.135,.217,.15),(-.073,.218,.159),(.017,.202,.149),
              (.05,.179,.137)],14)
    # Two-sided panels with gold piping. The centre back leaves room for tails.
    for sign in (-1,1):
        short=sign==-1
        drop=length*(.68 if short else 1)
        def pt(u,v):
            a=sign*(.33+1.88*u+(.82 if short else .28)*v)
            radius=.205+v*.074+.009*cos(4*tau*u)
            y=.035-v*drop*(.73+.27*sin(u*tau*.5))
            return (sin(a)*radius,y,cos(a)*(.162+v*.048))
        for step in range(12):
            u=step/12
            t=(step+1)/12
            for high,low,mat in [(0,.91,C),(.91,.95,G),(.95,1,A)]:
                a,b,c,d=pt(u,high),pt(t,high),pt(t,low),pt(u,low)
                if sign>0: a,b,c,d=b,a,d,c
                g.quad(mat,a,b,c,d)
                g.quad(mat,d,c,b,a)
        for u in (0,1):
            hero.kin.branch(g,G,pt(u,0),pt(u,1),.008,.005)
        g.egg(G,*pt(.5,1),.016,.025,.014,6)
    return g


def evening_top(cls):
    g=VesperPanel()
    # Class-specific jewellery sits on the opaque front panel.
    def bar(x,y,width,height,color,turn=0):
        g.box(color,x,y,.226-abs(x)*.29,width,height,.014,turn)
    for side in (-1,1):
        if cls=='guerrero':
            for i in range(3):
                bar(.063*side,.412-.037*i,.136-.022*i,.024,M,side*.4)
        elif cls=='cazador':
            for i in range(3):
                bar(side*(.048+.029*i),.356+.026*i,.024,.086,A,-side*.57)
        elif cls=='arcanista':
            for i in range(3):
                bar(side*(.036+.028*i),.415,.012,.112-.026*i,G,-side*.45)
        elif cls=='paladin':
            for i in range(3):
                bar(side*(.087-.017*i),.43-.032*i,.104,.022,G,side*.28)
        elif cls=='asesino':
            bar(.044*side,.386,.021,.128,M,-side*.62)
            bar(.06*side,.364,.013,.103,R,-side*.62)
        elif cls=='nigromante':
            for i in range(3):
                hero.kin.branch(g,W,(.019*side,.437-.037*i,.228),
                                ((.118-.017*i)*side,.467-.036*i,.167),.012,.004)
        else:
            for i in range(5):
                a=tau*(i+.5)/10
                g.egg(G,.061*side*sin(a),.401+.062*cos(a),.226,.013,.013,.012,5)
    g.box(G,0,.408,.235,.047,.047,.018,.785)
    g.box(J if cls!='asesino' else R,0,.408,.247,.026,.026,.01,.785)
    return g


def evening_arm(plate):
    g=kit.Piece()
    g.ring(S,[(-.316,.061,.064),(-.216,.069,.072),(-.132,.081,.081),
              (-.053,.079,.083),(.009,.086,.087),(.055,.071,.069),(.073,.037,.041)])
    g.band(G,-.198,.081,.085,.013)
    g.band(A,-.182,.087,.089,.034)
    g.band(G,-.144,.087,.089,.009)
    if plate:
        g.ring(F,[(-.079,.105,.112),(-.017,.104,.108),(.056,.091,.094),(.092,.043,.056)])
        g.band(G,-.08,.11,.114,.011)
    else:
        g.box(G,0,-.163,.095,.037,.037,.011,.785)
    return g


def parts():
    for sex in ('m','f'):
        for style in STYLES:
            key=sex+style
            for build in range(3): yield key+'Body'+str(build),torso(sex,build,style)
            for plate in (0,1): yield key+'Arm'+str(plate),arm(sex,style,plate)
            for cls in hero.CLASSES: yield key+'Top'+cls,harness(sex,style,cls)
    for i in (0,1): yield 'clasp'+str(i),clasp(i)
    for i in range(3): yield 'fvesperBody'+str(i),evening_body(i)
    for i in range(2): yield 'fvesperArm'+str(i),evening_arm(i)
    for cls in hero.CLASSES: yield 'fvesperTop'+cls,evening_top(cls)
    for i in (0,1,4,5): yield 'fvesperHem'+str(i),evening_skirt(i)


def build():
    original=kit.parts
    try:
        kit.parts=parts
        return kit.build()
    finally:
        kit.parts=original


if __name__=='__main__':
    OUT.write_bytes(build())
    print(OUT.name,len(list(parts())),OUT.stat().st_size)
