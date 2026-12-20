"""Sculpt in metres facing +Z. All pieces pivot on the existing combat rig."""
from pathlib import Path
import sys
from math import cos, sin, tau, hypot
from collections import defaultdict

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT/'tools/towns_c'))
import wardrobe as town
from wardrobe import Piece, SKIN, HAIR, COAT, LEG, TRIM, HIDE, GOLD, LINEN, INK, LIP, IRON, GEM, BOOT, SEAM, APRON, STEEL

SIDES = (-1, 1)


class Carving(Piece):
    def __init__(self, low=False):
        super().__init__()
        self.low = low

    def ring(self, m, rows, n=9, *args, **kwargs):
        super().ring(m, rows, max(4,n//2) if self.low else n, *args, **kwargs)

    def thorn(self, m, a, b, r, tip=.006, n=6):
        """Tapered closed sweep along an arbitrary 3D segment."""
        def unit(p):
            return tuple(x/hypot(*p) for x in p)

        def cross(u,v):
            x,y,z=u
            i,j,k=v
            return y*k-z*j,z*i-x*k,x*j-y*i

        axis=unit([b[i]-a[i] for i in range(3)])
        right=unit(cross(axis,(0,1,0) if abs(axis[1])<.95 else (1,0,0)))
        up=cross(axis,right)
        n=4 if self.low else n
        def circle(o,r):
            return [tuple(o[j]+r*(right[j]*cos(t*tau/n)+up[j]*sin(t*tau/n))
                          for j in range(3)) for t in range(n)]
        lo,hi=circle(a,r),circle(b,tip)
        for i in range(n):
            self.quad(m,lo[i-1],lo[i],hi[i],hi[i-1])
        for i in range(2,n):
            self.tri(m,lo[0],lo[i],lo[i-1])
            self.tri(m,hi[0],hi[i-1],hi[i])

    def scaled(self, x=1,y=1,z=1, dy=0):
        dest=Carving(self.low)
        for m,verts in self.faces.items():
            for i in range(0,len(verts),3):
                dest.tri(m,*[(a*x,b*y+dy,c*z) for (a,b,c),_ in verts[i:i+3]])
        return dest


def crown(g, high=False):
    g.band(GOLD,.19,.187,.175,.055)
    for i in range(7):
        a=i*tau/7
        g.thorn(GOLD,(.15*sin(a),.22,.15*cos(a)),(.214*sin(a),.46 if high else .336,.214*cos(a)),.055)
    g.box(GEM,0,.244,.18,.06,.06,.03,.785)


def mask(g,k):
    bones=k in ('archerS','skeleton','rey-esqueleto')
    demon=k in ('imp','lavaImp','goblin','ogre','ghoul')
    hood=k in ('archer','mage','cultist','ghost','wraith','senor-vacio')
    if k=='archer' and not g.low:
        g.faces=town.face(3).faces
    else:
        g.ring(SKIN, [(-.044,.064,.076,0,.052),(.042,.137,.144,0,.02),
                      (.17,.172,.152),(.265,.138,.13),(.30,.059,.071)])
        for s in SIDES:
            g.box(INK,.069*s,.128,.142,.105,.07,.034,s*.21)
            g.box(GEM,.069*s,.127,.162,.066,.027,.016,s*.21)
            if demon:
                g.thorn(SKIN,(.122*s,.14,0),(.28*s,.221,-.052),.071)
                g.thorn(LINEN,(.081*s,.011,.142),(.109*s,.094,.19),.024)
        g.box(INK,0,.036,.155,.135,.027,.018)
        if bones:
            g.box(INK,0,.085,.161,.039,.049,.016,.785)
            if not g.low:
                for i in range(-2,3):
                    g.box(LINEN,i*.029,.042,.167,.022,.047,.013)
    if hood:
        g.ring(COAT,[(-.04,.195,.163,0,-.054),(.19,.21,.193,0,-.05),
                     (.29,.182,.19),(.372,.069,.08,0,-.032)])
        for s in SIDES:
            g.thorn(TRIM,(.19*s,-.035,.115),(.132*s,.25,.156),.031,.018)
        g.box(GOLD,0,.258,.186,.068,.068,.018,.785)
        if k=='cultist':
            g.thorn(GOLD,(0,.14,.155),(0,-.062,.247),.073)
        elif k in ('senor-vacio','mage'):
            crown(g,k=='senor-vacio')
    elif k in ('knight','skeleton','archerS'):
        g.ring(IRON,[(.187,.188,.18),(.246,.188,.18),(.334,.076,.083)])
        g.band(GOLD,.182,.194,.185)
        if k=='knight':
            g.box(IRON,0,.031,.151,.257,.133,.067)
            g.box(GOLD,0,.139,.19,.037,.216,.025)
            g.thorn(COAT,(0,.31,0),(0,.412,-.292),.078)
    elif k=='rey-esqueleto':
        crown(g,True)
    elif k in ('imp','lavaImp','ogre'):
        for s in SIDES:
            g.thorn(HAIR,(.104*s,.215,0),(.201*s,.336,-.046),.071,.037)
            g.thorn(TRIM,(.201*s,.336,-.046),(.16*s,.451,-.09),.04)
    elif k=='goblin':
        g.band(COAT,.182,.181,.17,.067)
        g.thorn(HAIR,(0,.236,0),(0,.36,-.175),.092)
        g.thorn(SKIN,(0,.117,.127),(0,.075,.247),.046)
    elif k=='treant':
        for s in SIDES:
            g.thorn(HIDE,(.1*s,.18,.04),(.33*s,.51,0),.079,.036)
            g.thorn(HIDE,(.22*s,.33,0),(.45*s,.39,-.03),.041)
            g.egg(TRIM,s*.325,.521,0,.128,.119,.105,6)


def weapon(g,k,s,y):
    grip=(0,y,.046)
    if k in ('archer','archerS') and s==1:
        for d in SIDES:
            a,b=(.161,y+.324*d,.194),(.178,y+.533*d,.025)
            g.thorn(HIDE,grip,a,.039,.03)
            g.thorn(GOLD,a,b,.033)
            g.thorn(LINEN,b,(.178,y,.025),.008,.007,4)
    if s==1 and k=='knight':
        g.egg(IRON,.068,y,.149,.222,.309,.063)
        g.box(GOLD,.068,y,.222,.047,.561,.017)
        g.box(GOLD,.068,y+.045,.223,.397,.038,.017)
        g.box(GEM,.068,y+.045,.241,.087,.087,.019,.785)
    if s==-1:
        if k in ('cultist','mage','ogre'):
            g.thorn(HIDE,(.129,y-.45,-.027),(-.22,y+.75,.368),.036,.045)
            g.egg(IRON if k=='ogre' else GEM,-.22,y+.771,.368,.14,.164,.125,6)
            for d in SIDES:
                g.thorn(GOLD,(-.175,y+.57,.31),(-.22+.164*d,y+.876,.368),.05)
        if k in ('knight','goblin','skeleton','rey-esqueleto'):
            end=1.17 if k=='rey-esqueleto' else .82 if k=='knight' else .54
            g.thorn(HIDE,(0,y,-.19),(0,y,.174),.031,.036)
            g.box(GOLD,0,y,.148,.068,.285,.054)
            g.thorn(STEEL,(0,y,.154),(0,y+.16,end),.096,.011,4)
            g.box(GEM,0,y,.144,.078,.078,.082,.785)


def humanoid(k,parts,joints,legacy):
    spirits=k in ('wraith','ghost','senor-vacio')
    demon=k in ('imp','lavaImp')
    bones=k in ('archerS','skeleton','rey-esqueleto')
    tree=k=='treant'
    rock=k in ('golem','coloso-magma')
    boss=k in ('rey-esqueleto','senor-vacio','coloso-magma')
    armor=rock or boss or k in ('knight','skeleton')
    trunk='torso' if legacy else 'body'
    h=joints['head'][1]
    w=abs(joints['armR' if legacy else 'arm_1'][0]) if not spirits else .27
    start=0 if legacy else h*.42
    g=parts[trunk]
    mat=IRON if armor else SKIN if tree or demon or k in ('ogre','ghoul') else COAT
    g.ring(mat,[(-.04,.198,.139),(.183,.182,.144),(.387,.252,.178),(.502,.26,.161),(.621,.11,.104),(.704,.078,.081)])
    if bones and not boss:
        for i in range(3):
            g.band(SKIN,.236+i*.092,.226+i*.012,.177,.044)
    if spirits or k in ('mage','cultist'):
        robe=parts['skirt'] if legacy else Carving(g.low)
        robe.ring(COAT,[(-.725,.343,.279),(-.47,.261,.213),(.103,.195,.156)])
        if not g.low:
            for i in range(-2,3):
                robe.thorn(TRIM if i%2 else LEG,(i*.076,0,.139),(i*.171,-.87+.09*abs(i),.193),.057)
        if not legacy:
            # Taper in torso-local coordinates before applying the rig height.
            for mat_id,vertices in robe.scaled(y=.39 if spirits else .49).faces.items():
                g.faces[mat_id].extend(vertices)
            # The robe shares the torso on v2. Only shorten the hanging hem.
    if tree or rock:
        for i in range(-2,3):
            g.thorn(HIDE if tree else IRON,(i*.08,.24,.136),(i*.116,.574,.125),.082,.049)
    else:
        g.band(HIDE,.055,.211,.16,.085)
        g.box(GOLD,0,.097,.166,.099,.079,.024)
        g.box(LEG,0,-.046,.15,.205,.188,.027)
        g.box(TRIM,0,-.14,.165,.207,.022,.02)
        g.box(HIDE,0,.34,.169,.061,.587,.025,-.76)
        if k in ('archer','archerS'):
            g.box(HIDE,.106,.415,-.182,.148,.61,.13,-.27)
            if not g.low:
                for i in range(3):
                    g.thorn(LINEN,(.138+i*.043,.678,-.174),(.166+i*.045,.836,-.174),.014,.024)
    g.band(TRIM,.519,.229,.17,.059)
    g.box(GOLD,0,.427,.196,.123,.123,.052,.785)
    g.box(GEM,0,.427,.231,.076,.076,.034,.785)
    parts[trunk]=g.scaled(w/.265,(h-start)/.663,w/.265,start)
    head=parts['head']
    if rock:
        head.ring(SKIN,[(-.034,.111,.118),(.185,.196,.179),(.302,.133,.136)])
        head.box(INK,0,.12,.172,.27,.085,.044)
        head.box(GEM,0,.117,.199,.185,.038,.019)
        for i in range(-1,2):
            head.thorn(TRIM,(.09*i,.216,0),(.139*i,.441-.072*abs(i),-.052),.072)
    else:
        mask(head,k)
    if tree or k=='ogre' or rock:
        parts['head']=head.scaled(1.28,1.18,1.23)
    if k=='rey-esqueleto':
        cape=parts[trunk]
        cape.ring(COAT,[(-.529,.403,.121,0,-.344),(.459,.362,.096,0,-.199),(.551,.263,.085,0,-.127)])
        for side in SIDES:
            cape.thorn(GOLD,(side*.261,.51,-.143),(side*.386,-.513,-.36),.027,.016)
    if legacy and spirits:
        halo=parts['halo']
        for i in range(12):
            a=i*tau/12
            halo.box(GOLD,.591*sin(a),.23+.591*cos(a),0,.307,.052,.047,-a)
            halo.thorn(TRIM,(.6*sin(a),.23+.6*cos(a),0),(.773*sin(a),.23+.773*cos(a),0),.054)
    for s in SIDES:
        if legacy:
            tag='R' if s==-1 else 'L'
            arm='arm'+tag
            hand='hand'+tag
            leg='leg'+tag
        else:
            tag='_'+str(s)
            arm=('sleeve' if spirits else 'arm')+tag
            hand=arm
            leg='leg'+tag
        a=parts[arm]
        length=abs(joints['forearm'+tag][1]) if legacy else h*.423
        r=w*(.464 if tree or rock or k=='ogre' else .337)
        a.thorn(mat,(0,.045,0),(0,-length,.052),r*1.23,r*.79)
        a.egg(IRON if armor else TRIM,0,.014,0,r*1.49,r*1.25,r*1.43,7)
        if armor or tree or demon:
            a.thorn(GOLD if armor else HIDE,(s*r,.035,0),(s*r*1.97,r*1.94,0),r*.67)
        if legacy:
            a=parts['forearm'+tag]
            length=abs(joints[hand][1])
            a.thorn(mat,(0,0,0),(0,-length,0),r,r*.72)
        a.thorn(HIDE if not armor else IRON,(0,-length*.54,.028),(0,-length+.028,.034),r*1.13,r*.99)
        a.thorn(TRIM,(0,-length+.031,.028),(0,-length+.069,.028),r*1.08,r*1.08)
        y=0 if legacy else -length
        palm=parts[hand]
        palm.egg(SKIN if not armor else STEEL,0,y,.052,r,r*1.18,r)
        if k in ('ghoul','treant','wraith','imp','lavaImp'):
            for i in range(-1,2):
                palm.thorn(LINEN,(i*.054,y,.068),(i*.075,y-.168,.176),.024)
        pivot=next((j for j in joints if j.startswith('arma-')),None)
        if pivot and s<0:
            weapon(parts[pivot],k,s,0)
        else:
            weapon(palm,k,s,y)
        if spirits: continue
        length=abs(joints['shin'+tag][1]) if legacy else joints[leg][1]
        thigh=parts[leg]
        thigh.thorn(HIDE if tree else LEG,(0,.044,0),(0,-length+.039,0),w*.429,w*.288)
        if legacy:
            shin=parts['shin'+tag]
            length=abs(joints['foot'+tag][1])
            shin.thorn(SKIN,(0,.053,0),(0,-length,0),w*.34,w*.264)
            shoe=parts['foot'+tag]
            sole=-joints[leg][1]-joints['shin'+tag][1]-joints['foot'+tag][1]
        else:
            shin=shoe=thigh
            sole=-length
        shin.thorn(IRON if armor else BOOT,(0,-length*.48,.013),(0,-length+.056,0),w*.404,w*.341)
        shin.thorn(TRIM,(0,-length*.48,.012),(0,-length*.48+.044,.012),w*.416,w*.416)
        # Bevel the lower edge so the rigid boot can roll about the ankle.
        contact=(sole,w*.346,w*.204) if rock else (sole,w*.399,w*.683,0,.056)
        shoe.ring(IRON if rock else BOOT,[contact,(sole+.084,w*.399,w*.677,0,.056),
                                         (sole+.16,w*.296,w*.407)],7)
        if demon:
            wing(parts['winglet'+tag],s,.47)
    if demon:
        tail=parts['tail']
        tail.thorn(SKIN,(0,0,0),(0,.111,-.518),.063,.022)
        tail.thorn(TRIM,(0,.091,-.437),(0,.239,-.584),.066)


def wing(g,s,size):
    def point(x,y,z):
        return (s*x*size,y*size,z*size)
    elbow=point(.46,.52,-.16)
    g.thorn(HAIR,(0,0,0),elbow,.074*size,.064*size)
    tips=[point(.085,-.18,-.24),point(.43,-.215,-.31),point(.81,-.082,-.21),point(1.13,.262,-.147)]
    for i,t in enumerate(tips):
        g.thorn(TRIM,elbow,t,.031*size)
        if not i: continue
        a=tips[i-1]
        b=tuple((x+y)*.5 for x,y in zip(a,t))
        crease=(b[0],b[1]+.086*size,b[2]-.049*size)
        for q,r in [(a,crease),(crease,t)]:
            g.tri(COAT,elbow,q,r)
            g.tri(COAT,elbow,r,q)


def canine(k,p):
    g=p['body']
    g.egg(SKIN,0,.691,0,.271,.294,.702,10)
    g.egg(HAIR,0,.806,.354,.317,.341,.294)
    g.thorn(HIDE,(0,.781,.413),(0,.824,.527),.312,.271,9)
    g.box(GOLD,0,.639,.598,.145,.153,.061,.786)
    head=p['head']
    head.egg(SKIN,0,0,.063,.213,.213,.243)
    head.thorn(TRIM,(0,-.057,.124),(0,-.074,.412),.153,.09)
    head.egg(INK,0,-.028,.405,.083,.055,.059,6)
    for s in SIDES:
        head.thorn(HAIR,(s*.136,.116,.041),(s*.22,.362,.022),.103)
        head.box(GEM,s*.117,.061,.254,.076,.038,.028,s*.34)
        head.thorn(LINEN,(s*.082,-.113,.334),(s*.097,-.203,.325),.028)
        if k!='wolf':
            for i in range(3):
                z=.32-i*.183
                g.thorn(TRIM,(s*.128,.935,z),(s*.222,1.318-i*.071,z-.181),.091)
        for t in SIDES:
            l=p[f'leg_{s}_{t}']
            knee=(0,-.271,.088*t)
            l.thorn(SKIN,(0,.02,0),knee,.113,.072)
            l.thorn(HAIR,knee,(0,-.517,0),.081,.057)
            l.ring(TRIM,[(-.58,.079,.123,0,.053),(-.526,.093,.126,0,.053),(-.472,.062,.061)],6)
    tail=p['tail']
    tail.thorn(HAIR,(0,0,0),(0,.134,-.341),.075,.135)
    tail.thorn(TRIM,(0,.134,-.341),(0,.021,-.619),.132)


def arachnid(k,p):
    scorp=k=='scorp'
    queen=k=='matriarca-arana'
    g=p['body' if scorp else 'torso']
    g.egg(HAIR,0,.432 if scorp else 0,0,.35,.235,.537)
    abdomen=g if scorp else p['abdomen']
    h=.47 if scorp else .0
    abdomen.egg(SKIN,0,h,-.19,.368,.345,.442)
    for i in range(-2,3):
        abdomen.box(GOLD if i==0 else TRIM,i*.079,h+.348-abs(i)*.022,-.199,.048,.034,.298-.079*abs(i))
        if queen: abdomen.thorn(GOLD,(i*.079,.231,-.229),(i*.151,.565,-.313),.065)
    head=p['head']
    head.egg(IRON,0,.014,0,.261,.204,.226)
    for s in SIDES:
        for i in range(3):
            head.egg(GEM,s*(.045+.06*i),.062+.032*i,.226-.031*i,.036,.037,.04,5)
        if scorp:
            claw=p['claw_'+str(s)]
            claw.thorn(HAIR,(0,0,0),(.225*s,.031,.213),.077,.121)
            for d in SIDES:
                claw.thorn(IRON,(.226*s,.04,.22),(s*.219+d*.137,.058,.474),.082,.033)
                claw.thorn(TRIM,(s*.219+d*.137,.058,.474),(.22*s,.072,.601),.047)
        else:
            p['fang'+('L' if s>0 else 'R')].thorn(LINEN,(0,0,0),(-.041*s,-.171,.083),.063)
        for i in range(4):
            key=f'leg_{s}_{i}' if scorp else 'leg'+('L' if s>0 else 'R')+str(i+1)
            leg=p[key]
            z=(1.5-i)*.192
            joint=(s*(.38+.092*sin(i)),.209,z)
            foot=(.582*s,-.42 if scorp else -.40625,z*1.7)
            leg.thorn(IRON,(0,0,0),joint,.067,.055)
            leg.thorn(TRIM,joint,(joint[0],.144,z),.077,.062)
            leg.thorn(HAIR,joint,foot,.064)
    if scorp:
        tail=p['tail']
        arc=[(0,0,0),(0,.201,-.229),(0,.49,-.235),(0,.709,-.023),(0,.727,.213)]
        for a,b in zip(arc,arc[1:]):
            tail.thorn(IRON,a,b,.116,.084)
        tail.thorn(GEM,arc[-1],(0,.472,.469),.102)


def dragon(p):
    g=p['torso']
    g.egg(SKIN,0,.047,0,.444,.438,.77,12)
    g.egg(TRIM,0,-.102,.275,.37,.33,.467)
    p['neck'].thorn(SKIN,(0,-.192,-.24),(0,.311,.376),.334,.171,9)
    head=p['head']
    head.egg(SKIN,0,.03,.062,.26,.192,.284)
    head.thorn(TRIM,(0,.01,.108),(0,.016,.468),.143,.093)
    p['jaw'].thorn(HAIR,(0,-.068,0),(0,-.074,.29),.103,.07)
    for i in range(5):
        g.thorn(GOLD,(0,.27,.353-.202*i),(0,.65-.046*i,.282-.22*i),.126)
    for s in SIDES:
        head.thorn(GOLD,(.137*s,.134,-.011),(.228*s,.325,-.355),.092)
        head.box(GEM,s*.154,.097,.253,.1,.039,.023,.391*s)
        for i in range(3):
            head.thorn(LINEN,(s*.094,-.031,.43-i*.068),(s*.11,-.116,.41-i*.068),.023)
        side='R' if s<0 else 'L'
        wing(p['wing'+side],s,1.19)
        for name in ['leg','arm']:
            l=p[name+side]
            l.thorn(SKIN,(0,.176,0),(0,-.362,.041),.195,.097)
            l.egg(HAIR,0,-.416,.012,.145,.146,.196)
            for i in range(-1,2):
                l.thorn(LINEN,(i*.069,-.424,.133),(i*.091,-.438,.339),.041)
    p['tail1'].thorn(SKIN,(0,0,0),(0,-.064,-.532),.242,.123)
    p['tail2'].thorn(TRIM,(0,0,0),(0,-.1,-.617),.133)


def ice(p):
    # This guardian has an 11-bone skin. Limbs grow along bone-local +Y.
    chest=p['spine']
    chest.egg(IRON,0,.387,0,.422,.417,.283)
    chest.box(GOLD,0,.407,.276,.213,.213,.067,.785)
    chest.box(GEM,0,.407,.311,.135,.135,.049,.785)
    p['root'].egg(HIDE,0,.127,0,.315,.187,.213)
    mask(p['head'],'knight')
    for side in ('L','R'):
        for label,r,l in [('upper',.166,.298),('lower',.144,.334),('thigh',.133,.229),('shin',.124,.308)]:
            g=p[label+side]
            g.thorn(IRON,(0,-.063,0),(0,l,0),r,r*.77)
            g.thorn(TRIM,(0,l*.673,0),(0,l*.825,0),r,r)
            if label=='upper':
                for i in range(-1,2):
                    g.thorn(GEM,(.084*i,.035,0),(.142*i,-.32+.064*abs(i),0),.095)
            if label=='lower': g.egg(STEEL,0,l,0,.162,.161,.165)


def sculpt(k,joints,legacy,low):
    p=defaultdict(lambda:Carving(low))
    if k in ('wolf','wolfdark','frostwolf'):
        canine(k,p)
        size=joints['head'][1]/.89
        for name in p:
            p[name]=p[name].scaled(size,size,size)
    elif k in ('spider','scorp','matriarca-arana'):
        arachnid(k,p)
    elif k=='dragon-ancestral':
        dragon(p)
    elif k=='frost_guardian':
        ice(p)
    elif k=='bat':
        p['body'].egg(SKIN,0,.922,0,.183,.304,.164)
        mask(p['head'],'imp')
        for s in SIDES:
            wing(p['wing_'+str(s)],s,.94)
            p['body'].thorn(LINEN,(s*.082,.761,0),(s*.132,.574,.071),.043)
    elif k=='slime':
        g=p['body']
        g.ring(SKIN,[(0,.398,.375),(.148,.508,.45),(.46,.397,.362),(.693,.212,.177,.069,0),(.763,.044,.057,.139,0)],12)
        for i in range(7):
            a=i*tau/7
            g.egg(TRIM,.397*sin(a),.124,.37*cos(a),.144,.118,.139,6)
        for s in SIDES:
            g.box(INK,s*.136,.381,.376,.119,.094,.048,s*.318)
            g.box(GEM,s*.136,.382,.401,.069,.053,.018,s*.318)
    else:
        humanoid(k,p,joints,legacy)
    return p
