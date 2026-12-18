"""Public street layout. House positions specify thresholds, never the centre of a block."""
from math import pi, cos, sin
from random import Random
from kit import Part, DARK, WOOD, OAK, HONEY, BASE, STONE, EDGE, LIME, IRON, GOLD, LIGHT, RED, JADE, tint
from buildings import HOUSES, house, portal, tower, wall

R=38
STEP=1.45
# x, z and centre of the landing. Homes are private, only i0..i3 are services.
LOTS=[('i0',-14,13),('i1',14,13),('i2',-14,-5),('i3',14,-5)]
for side in (-1,1):
    LOTS += [('birch',side*29,-5),('loft',side*29,13),('cider',side*28,27),
             ('birch',side*13,27),('loft',side*28,-20),('cider',side*9,-20)]
WAYS=[[0,-36,0,36,4.6],[-36,-20,36,-20,4],[-30,-5,30,-5,3.5],
      [-30,13,30,13,3.6],[-29,27,29,27,3.4],[-22,-20,-22,27,3.2],
      [22,-20,22,27,3.2],[-22,3,22,3,3.2]]
TREES=[(-7,7),(7,7),(-7,-12),(7,-12),(-6,21),(6,21),(-31,1),(31,1)]
LAMPS=[(-4,9),(4,9),(-4,-8),(4,-8),(-19,15),(19,15),(-19,-3),(19,-3),(-25,25),(25,25),(-19,-18),(19,-18)]


def pavement():
    g=Part()
    rand=Random(78)
    # Visible behind the ramparts at the edge of the orthographic camera.
    # Physics still stops at the wall.
    g.floor('30483b',0,-.21,0,2*R+38,2*R+38)
    edge=Random(646)
    for axis in range(4):
        for i in range(18):
            a,b=edge.uniform(-48,48),(-1 if axis%2 else 1)*edge.uniform(41,50)
            x,z=(a,b) if axis<2 else (b,a)
            g.egg(edge.choice(['485448','465450','545962']),x,-.37,z,
                  edge.uniform(.63,1.94),edge.uniform(.78,1.69),edge.uniform(.8,1.97),6)
    for i in range(-R,R):
        for j in range(-R,R):
            x,z=i+.5,j+.5
            plaza=x*x+z*z<6.7**2
            road=any(a-w*.5<x<b+w*.5 and c-w*.5<z<d+w*.5 for a,c,b,d,w in WAYS)
            if road or plaza:
                g.floor('554843',x,.009,z,1,1)
                for s in [-.249,.249]:
                    g.floor(tint('938073' if plaza else '947b65',rand.uniform(.87,1.08)),x,.024,z+s,.967,.46)
            else:
                g.floor(tint('435c45',rand.uniform(.94,1.05)),x,.001,z,1,1)
                if rand.random()<.25:
                    for _ in range(3):
                        g.floor(rand.choice(['556b48','345346','536744']),x+rand.uniform(-.34,.34),.008,z+rand.uniform(-.36,.36),rand.uniform(.07,.22),.073)
    for r in (2.15,5.8):
        for i in range(56):
            a,b=2*pi*i/56,2*pi*(i+.95)/56
            g.quad('ddad69' if i%7==0 else 'b4a282',
                   *[(rad*sin(t),.029,rad*cos(t)) for rad,t in [(r,a),(r+.18,a),(r+.18,b),(r,b)]])
    return g


def pine():
    g=Part()
    g.post(WOOD,0,0,.24,2)
    for y,r,c in [(1,1.43,'203b39'),(2.23,1.22,'285149'),(3.38,.92,'386656')]:
        g.post(c,0,0,r,2.72,y,9,.055)
    return g


def garden(seed):
    g=Part()
    rand=Random(seed)
    g.box(WOOD,0,.18,0,3.2,.35,.96)
    g.box(EDGE,0,.34,0,3.28,.14,1)
    for _ in range(18):
        x,z=rand.uniform(-1.37,1.37),rand.uniform(-.27,.27)
        h=rand.uniform(.54,.84)
        g.egg(rand.choice(['35694b','567337','839348']),x,.53,z,.26,h-.34,.24,5)
        g.egg(rand.choice(['fba951','efb892','d96857']),x,h+.065,z,.091,.089,.094,5)
    return g


def well():
    g=Part()
    g.post(BASE,0,0,1.23,.35,n=12)
    g.post('36777c',0,0,.972,.28,.35,12)
    for i in range(12):
        a=pi*i/6
        # Cylindrical stone drum with a copper lip.
        g.post(EDGE if i%2 else STONE,1.02*sin(a),1.02*cos(a),.274,.54,.3,8)
    for s in (-1,1):g.box(WOOD,s,1.35,0,.156,2.32,.19)
    g.box(OAK,0,2.38,0,2.47,.19,.24)
    g.post(HONEY,.32,0,.025,1.25,1.18)
    g.post(WOOD,.32,0,.24,.33,.99,9,.29)
    return g


def service(kind):
    g=Part()
    if kind=='stash':
        g.box(OAK,0,.47,0,1.86,.84,1.04)
        g.box(HONEY,0,.92,0,1.95,.24,1.08)
        for s in (-1,1):g.box(IRON,.69*s,.55,0,.13,1.07,1.14)
        g.stud(GOLD,0,.74,.63,.227)
    elif kind=='cube':
        g.post(BASE,0,0,.92,.28,n=8)
        g.post(STONE,0,0,.63,.68,.28,8)
        g.post(GOLD,0,0,.73,.1,.96,8)
        g.box(JADE,0,1.72,0,.92,.92,.92,pi/4)
        g.stud(GOLD,0,1.72,.484,.49)
        g.stud('9cf7ec',0,1.72,.54,.33)
    else:
        g.post(OAK,0,0,.67,.82)
        g.box(IRON,0,1,0,.72,.55,.65)
        g.box(BASE,0,1.38,0,1.7,.28,.73)
        g.box(EDGE,0,1.55,0,1.64,.06,.72)
        g.stud(GOLD,0,1,.37,.19)
    return g


def build():
    nodes=[]
    data=dict(extent=R,roads=WAYS,buildings=[],solids=[],lights=[],smoke=[],trees=TREES,occluders=[])
    loc={'world':[0,R-2],'training':[0,20]}
    def add(name,geo,x,z,angle=0):
        nodes.append((name,geo,[x,0,z],angle))
    def solid(x,z,w,d,h=2):
        data['solids'].append([x,z,w,d,h])
    add('Plaza',pavement(),0,0)
    kits={k:house(k) for k in HOUSES}
    for i,(k,x,stop) in enumerate(LOTS):
        w,d,h,r,*_=HOUSES[k]
        front=stop-STEP
        center=front-d/2
        name=k if k.startswith('i') else 'Home%d'%i
        add(name,kits[k],x,front)
        solid(x,center,w+.24,d+.24,h)
        data['occluders'].append(name)
        data['buildings'].append([name,x,front,w,d])
        if k.startswith('i'):
            loc[k]=[x,front+STEP]
            data['lights'].append([x-1.36,2.24,front+.72,'ffab53'])
        if k in ('i0','i1','cider') and abs(x)<20:
            data['smoke'].append([name,x-w*.3,h+r+(1.13 if k=='i0' else .45),front-d*.57])
    # A continuous foundation. Each break in the battlements is filled by a physical gate.
    turret=tower()
    for sx in (-1,1):
        for sz in (-1,1):
            add('Bastion%d%d'%(sx+1,sz+1),turret,sx*R,sz*R)
            solid(sx*R,sz*R,3.06,3.06,5)
    for i,(key,x,z,turn,c) in enumerate([('ruins',0,-R,0,RED),('crypt',-R,-20,pi/2,'a699c3'),
                                        ('caverns',R,-20,-pi/2,JADE),('South',0,R,pi,'51ad98')]):
        side=abs(x)==R
        add(key,portal(c),x,z,turn)
        if key!='South':loc[key]=[x if not side else x-2*(1 if x>0 else -1),z if side else z+2]
        axis=z if side else x
        for j,(u,v) in enumerate([(-R,axis-2.43),(axis+2.43,R)]):
            m=(u+v)*.5
            add('Wall%d%d'%(i,j),wall(v-u),x if side else m,m if side else z,turn)
            mid=axis+(-3.76 if j==0 else 3.76)
            tx,tz=(x,mid) if side else (mid,z)
            add('Watch%d%d'%(i,j),turret,tx,tz)
            solid(tx,tz,3.12,3.12,4)
        solid(x,0,1,2*R,3) if side else solid(0,z,2*R,1,3)
    # The south gate now leads to the world. Keep the threshold on walkable paving.
    for s in (-1,1):
        data['lights'].append([s*1.87,2.42,R-1.14,'7bdcb8'])
    for key,x,z in [('smith',-21,13),('cube',21,13),('stash',5,13)]:
        loc[key]=[x,z]
        add(key,service(key),x,z-1.94)
        solid(x,z-1.94,1.82,1.02,1.02)
    add('Well',well(),-4,0)
    solid(-4,0,2.28,2.29,1)
    for i,(x,z) in enumerate(LAMPS):
        g=Part()
        g.post(IRON,0,0,.102,2.29)
        g.post(BASE,0,0,.26,.47,n=8)
        g.lantern(0,2.22,0)
        add('Post%d'%i,g,x,z)
        solid(x,z,.39,.39,1.8)
        if abs(x)<=5:data['lights'].append([x,2.47,z,'ffbc68'])
    for i,(x,z) in enumerate(TREES):solid(x,z,.58,.58,2)
    for i,(x,z) in enumerate([(s*a,b) for s in (-1,1) for a,b in ((5,-23),(33,-9),(15,17),(21,32),(9,30),(28,17))]):
        add('Planter%d'%i,garden(i),x,z)
        solid(x,z,3.2,.94,.58)
    for s in [-1,1]:
        g=Part()
        for i in range(3):
            g.barrel(i-1,0) if s==-1 else g.crate(i-1,0,w=.91)
        add('Goods%d'%(s+1),g,s*17,4.54)
        solid(s*17,4.54,3,.91,1)
    terraces(add,solid,data['occluders'].append)
    forest=pine()
    rand=Random(42)
    for i in range(48):
        a,b=rand.uniform(-42,42),rand.choice([-1,1])*rand.uniform(40,45)
        add('Pine%d'%i,forest,a if i%2 else b,b if i%2 else a)
    data['locations']=loc
    return nodes,data


def stall(awning,stock):
    g=Part()
    g.box(OAK,0,.52,0,3.36,.88,1.24)
    g.box(HONEY,0,1,0,3.64,.115,1.35)
    for s in (-1,1):
        g.box(WOOD,1.59*s,1.39,-.47,.15,2.76,.17)
        g.lantern(1.57*s,1.82,.02)
    for i in range(9):
        x=(i-4)*.428
        c=LIME if i%2 else awning
        g.box(c,x,2.64,0,.426,.096,1.96)
        g.box(c,x,2.49,.924,.426,.266,.103)
        g.box(c,x,2.35,.924,.297,.297,.1,pi/4)
    for i in range(3):
        x=(i-1)*1.07
        g.box(WOOD,x,1.12,0,.98,.16,1.08)
        for j in range(3):
            for k in range(3):
                g.egg(stock[i],x+(j-1)*.28,1.27,(k-1)*.28,.145,.148,.14,5)
    return g


def orchard():
    g=Part()
    g.post(WOOD,0,0,.244,2.38,n=7,tip=.145)
    for i,c in enumerate(['375638','638043','58733e','739141']):
        a=i*pi*.63
        x,z=cos(a)*.61,sin(a)*.61
        g.egg(c,x,2.22+i*.32,z,1.06,1.04,1.13,7)
        for j in (-1,1):
            g.egg('d65d37',x+j*.55,2.2+i*.32,z+.87,.116,.14,.111,6)
    return g


def terraces(add,solid,mask):
    for i,(x,c,stock) in enumerate([(-15,RED,['c95433','eeaa47','84a75f']),(15,JADE,['728249','ac4536','7d506a'])]):
        key='Awning%d'%i
        add(key,stall(c,stock),x,-.63)
        solid(x,-.63,3.47,1.29,1)
        mask(key)
    # Fruit terraces define the limits of the settlement, clear of all forecourts.
    apple=orchard()
    for i,(x,z) in enumerate([(s*a,b) for s in (-1,1) for a,b in
            ((17,-27),(20,-31),(14,-31),(31,-32),(28,-31),(9,18),(33,20),
             (34,10),(32,32),(28,33),(14,34),(9,33),(5,-28),(34,-14),(33,-3))]):
        name='Orchard%d'%i
        add(name,apple,x,z,i*pi/7)
        solid(x,z,.49,.49,2)
        mask(name)
    for i,(x,z) in enumerate([(s*a,b) for s in (-1,1) for a,b in
            ((15,-25),(21,-25),(27,31),(13,32),(29,-29))]):
        g=Part()
        for y in (.35,.71):g.box(OAK,0,y,0,5.84,.117,.154)
        for dx in [-2.82,0,2.82]:
            g.box(WOOD,dx,.46,0,.192,.94,.22)
            g.box(HONEY,dx,.946,0,.28,.1,.27)
        add('Fence%d'%i,g,x,z)
        solid(x,z,5.84,.204,.89)
