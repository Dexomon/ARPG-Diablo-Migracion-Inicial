"""Measured interiors. Walls, furniture, interaction anchors and collision use the same grid."""
from math import pi
from random import Random
from kit import Part, DARK, WOOD, OAK, HONEY, BASE, STONE, EDGE, LIME, IRON, GOLD, LIGHT, RED, JADE, INK, tint

TILE=2.0
# Rows use # for solid walls. Service and prop order matches InteriorCatalog.
ROOMS={
'i0':('b94826','forge',[
    '###########',
    '#......####',
    '#........##',
    '#.........#',
    '#.........#',
    '#.........#',
    '###.......#',
    '###.....###',
    '####...####',
    '#####.#####'],
    [('herrero',3,3),('armero',7,4)],
    [('forge',3,1),('anvil',2,3),('rack',6,1),('rack',8,2),('barrel',1,4),
     ('table',7,3),('crate',1,5),('table',8,6),('barrel',7,6),('crate',3,7)]),
'i1':('328471','oak',[
    '###########',
    '##.......##',
    '##.......##',
    '#.........#',
    '#.........#',
    '#.........#',
    '##.......##',
    '###.....###',
    '####...####',
    '#####.#####'],
    [('mercader',3,4),('joyero',7,4)],
    [('shelf',2,1),('shelf',3,1),('shelf',7,1),('counter',3,3),('crate',1,5),
     ('barrel',9,4),('rug',5,4),('lamp',2,6),('lamp',8,6),('crate',8,2)]),
'i2':('af3844','oak',[
    '#############',
    '#.....##....#',
    '#...........#',
    '#...........#',
    '#...........#',
    '###.......###',
    '###.......###',
    '###.......###',
    '#####...#####',
    '######.######'],
    [('tablon',3,3),('cocinero',9,3),('posadero',8,6)],
    [('table',4,6),('bench',3,6),('bench',5,6),('fire',9,1),('board',3,1),
     ('shelf',11,1),('rug',6,4),('bench',9,6),('barrel',11,3),('banner',1,1),('lamp',5,1)]),
'i3':('344e91','marble',[
    '###########',
    '####...####',
    '###.....###',
    '#.........#',
    '#.........#',
    '#.........#',
    '###.....###',
    '###.....###',
    '####...####',
    '#####.#####'],
    [('mapa',2,4),('sacerdote',5,3)],
    [('altar',5,1),('candle',4,2),('candle',6,2),('bench',4,6),('bench',6,6),
     ('pillar',3,5),('pillar',7,5),('rug',5,5),('lamp',3,7),('lamp',7,7),
     ('banner',1,3),('banner',9,3)])
}


def furniture(kind,c,room):
    g=Part()
    if kind=='barrel':g.barrel(0,0,r=.53)
    elif kind=='crate':
        g.crate(0,0,w=1.35)
        g.crate(-.22,0,.92,.81)
    elif kind in ('forge','fire'):
        g.box(BASE,0,1.57,-.51,1.64,3.14,.7)
        g.box(INK,0,.85,-.15,1.66,1.62,.16)
        g.box(STONE,0,.26,0,1.89,.44,1.39)
        g.arch('a56142',0,1.27,.19,.82,.28,.68)
        for s in [-1,1]:
            for i in range(3):g.box('8d5041',s*.82,.56+i*.28,.22,.24,.26,.71)
        g.box('dc5030',0,.506,.14,1.39,.091,.8)
        for i in range(7):
            g.post('ff7823',.18*(i-3),.15,.149,.47+.24*((i*5)%3),.52,6,.01)
            g.post('ffdc69',.17*(i-3),.282,.091,.3+.14*((i*5)%3),.54,6,.01)
        g.box(EDGE,0,2.34,0,1.98,.21,1.09)
        if kind=='fire':
            g.box(DARK,0,1.11,.58,1.48,.07,.07)
            g.post(IRON,0,.54,.34,.4,.63,9,.26)
            g.post('c06137',0,.54,.22,.04,1.03)
    elif kind=='anvil':
        g.post(WOOD,0,0,.48,.66)
        g.box(IRON,0,.99,0,.63,.64,.58)
        g.box(EDGE,0,1.23,0,1.46,.24,.68)
        g.box(BASE,0,.71,0,1.03,.15,.7)
    elif kind in ('shelf','rack','board','banner'):
        if kind=='banner':
            g.post(GOLD,0,0,.06,2.96)
            g.box(GOLD,0,2.81,0,1.34,.118,.15)
            g.box(c,0,1.77,.14,1.09,2.01,.12)
            g.box(c,0,.83,.145,.77,.77,.12,pi/4)
            g.stud(GOLD,0,1.74,.249,.48)
            g.stud(LIGHT,0,1.74,.32,.24)
            g.post(BASE,0,0,.39,.23)
        else:
            g.box(WOOD,0,1.19,-.36,1.81,2.36,.16)
            for s in (-1,1):g.box(OAK,s*.854,1.17,-.19,.131,2.34,.63)
            if kind=='board':
                for i in range(7):
                    x,y=-.57+.37*(i%4),1.08+(i//4)*.58
                    g.box('dfbd83' if i%2 else LIME,x,y,-.23,.31,.49,.085,(-1)**i*.13)
                    g.stud(RED,x,y+.143,-.165,.066)
                g.box(HONEY,0,2.11,-.16,1.87,.15,.32)
            elif kind=='rack':
                for y in (.7,1.68):g.box(HONEY,0,y,-.19,1.68,.17,.43)
                for i in range(4):
                    x=(i-1.5)*.37
                    g.box(IRON,x,1.04,.084,.27,1.14,.12)
                    g.box(GOLD,x,1.41,.17,.25,.08,.074)
                    g.box(EDGE,x,1.67,.094,.15,.45,.12)
            else:
                for i in range(4):
                    g.box(HONEY,0,.31+.6*i,-.12,1.76,.09,.67)
                    for j in range(6):
                        x=(j-2.5)*.253
                        g.post([JADE,RED,GOLD,EDGE][(i+j)%4],x,.04,.113,.304+.09*(j%2),.36+.6*i)
                        g.post(LIME,x,.04,.062,.084,.66+.6*i+.09*(j%2))
    elif kind in ('table','bench','counter','altar','gems','map'):
        bench=kind=='bench'
        h=.53 if bench else 1.01
        w=1.73
        d=.68 if bench else 1.13
        for s in [-1,1]:
            for q in [-1,1]:g.box(WOOD,s*.71,h/2,q*d*.34,.166,h,.17)
        if kind in ('altar','counter','gems'):
            g.box(EDGE if kind=='altar' else OAK,0,h*.5,0,1.56,h,.94)
            g.box(c,0,h*.65,.49,.9,.72,.12)
            g.stud(GOLD,0,h*.65,.58,.26)
        g.box(LIME if kind=='altar' else HONEY,0,h,0,w,.17,d)
        if kind=='map':
            g.box('edc780',0,h+.1,0,1.44,.03,.87)
            for i in range(5):g.post(RED if i%2 else JADE,.23*(i-2),.16*(-1)**i,.065,.06,h+.13)
        if kind in ('counter','gems','table'):
            for i in range(4):
                x=(i-1.5)*.35
                if kind=='gems':g.egg(['42cec3','da436b','eca146','686ce3'][i],x,1.27,0,.149,.199,.149,5)
                elif room=='i2':
                    g.post('eedfb3',x,.16*(-1)**i,.166,.054,1.11)
                    g.post('9e582b',x,.16*(-1)**i,.119,.079,1.164)
                else:g.post([DARK,GOLD,OAK,JADE][i],x,0,.126,.27,1.11,8)
        if kind=='altar':
            g.post(GOLD,0,-.14,.053,1.65,1)
            g.stud(GOLD,0,2.15,-.05,.66)
            g.stud(LIGHT,0,2.15,.03,.39)
    elif kind=='pillar':
        for y,r,h in ((0,.61,.26),(.26,.48,.22),(.47,.37,1.82),(2.28,.49,.19),(2.47,.59,.18)):
            g.post(LIME if r<.5 else GOLD,0,0,r,h,y,8)
    elif kind=='lamp':
        g.post(IRON,0,0,.091,1.83)
        g.post(BASE,0,0,.38,.26)
        g.lantern(0,1.83,0)
    elif kind=='candle':
        g.post(EDGE,0,0,.46,.84)
        for i in range(3):
            x=(i-1)*.229
            h=.4 if i!=1 else .68
            g.post(LIME,x,0,.091,h,.84)
            g.egg(LIGHT,x,.91+h,0,.066,.124,.066,6)
    elif kind=='rug':
        g.floor(c,0,.049,0,3.3,3.45)
        for j in (-1,1):
            g.floor(GOLD,1.5*j,.051,0,.062,3.27)
            g.floor(GOLD,0,.052,1.59*j,3.07,.061)
        g.post(GOLD,0,0,.92,.006,.053,8)
        g.post(c,0,0,.78,.006,.06,8)
        g.post(GOLD,0,0,.42,.006,.067,4)
    else:raise ValueError(kind)
    return g


def build(key):
    accent,style,rows,services,props=ROOMS[key]
    w,h=len(rows[0]),len(rows)
    assert all(len(row)==w for row in rows)
    def pos(i,j):return ((i-(w-1)*.5)*TILE,(j-(h-1)*.5)*TILE)
    nodes=[]
    g=Part()
    solids=[]
    lights=[]
    rng=Random(int(key[-1])+78)
    g.floor('14171f',0,-.34,0,88,72)
    for j,line in enumerate(rows):
        for i,t in enumerate(line):
            x,z=pos(i,j)
            if t=='#':
                near=lambda a,b: 0<=a<w and 0<=b<h and rows[b][a]=='.'
                back=near(i,j+1)
                if back or near(i+1,j) or near(i-1,j) or near(i,j-1):
                    # Cut the camera-facing wall down to a sill.
                    ht=3.34 if back else (.57 if near(i,j-1) else 1.33)
                    g.box(STONE if style!='oak' else WOOD,x,ht/2,z,TILE,ht,TILE)
                    cap=EDGE if style=='marble' else (WOOD if style=='oak' else STONE)
                    g.box(cap,x,ht,z,TILE,.113,TILE)
                    g.floor(tint(cap,.76),x,ht+.06,z,1.82,1.82)
                    g.floor(tint(cap,.88),x,ht+.065,z,1.66,1.66)
                    if style=='oak':
                        for side in [-.79,.79]:
                            g.floor(HONEY,x+side,ht+.071,z,.065,1.68)
                    if back:
                        if style=="oak":g.box(OAK,x,1.71,z+.98,1.99,3.12,.074)
                        g.box(DARK,x-.91,1.68,z+1.04,.174,3.37,.183)
                        g.box(EDGE if style!='oak' else HONEY,x,3.09,z+1.04,2,.18,.21)
                        if i%2==1:g.window(x,2.06,z+1.09,.458,'90e2de' if style=='marble' else LIGHT)
                continue
            g.floor(BASE if style!='oak' else DARK,x,.003,z,2,2)
            if style=='oak':
                for k in range(6):
                    # Stagger alternate rows, including cut ends at the walls.
                    pieces=[(0,1.976)] if k%2==0 else [(-.5,.976),(.5,.976)]
                    for shift,span in pieces:
                        g.floor(tint('915434' if key=='i2' else '905e40',rng.uniform(.88,1.11)),x+shift,.019,z+(k-2.5)/3,span,.316)
            else:
                for a in [-1,1]:
                    for b in [-1,1]:
                        shade=('c7beb0' if a==b else '829dae') if style=='marble' else '70534a'
                        g.floor(tint(shade,rng.uniform(.89,1.06)),x+.5*a,.019,z+.5*b,.969,.972)
            if style=='forge' and j<=4 and i<=4:
                for _ in range(14):
                    g.floor(rng.choice(['462d2b','75402a','c27846']),x+rng.uniform(-.8,.8),.026,z+rng.uniform(-.85,.85),.071,.054)
            if style=='marble':
                g.post('b89253',x,z,.093,.007,.022,4)
            if i==w//2 and j>=h//2:
                g.floor(accent,x,.033,z,1.46,2)
                for s in (-1,1):g.floor(GOLD,x+s*.62,.037,z,.061,2)
    for s in (-1,1):
        g.box(EDGE,s*.913,.57,pos(w//2,h-1)[1],.165,1.14,1.7)
        g.lantern(s*.913,1.14,pos(w//2,h-1)[1])
    nodes.append(('Chamber',g,[0,0,0],0))
    extra={'i1':[('gems',7,3),('counter',2,3),('gems',8,3),('barrel',7,2)],
           'i3':[('map',2,3),('candle',8,3),('candle',8,5)],
           'i2':[('counter',8,5),('table',10,3),('barrel',10,1),('bench',1,4),('barrel',1,3)],
           'i0':[('barrel',2,1),('crate',1,1),('table',6,3),('rack',9,3)]}
    for n,(kind,i,j) in enumerate(props+extra.get(key,[])):
        x,z=pos(i,j)
        nodes.append((kind+str(n),furniture(kind,accent,key),[x,0,z],0))
        if kind!='rug':
            width,depth={'bench':(1.73,.68),'table':(1.73,1.13),'barrel':(1.06,1.06),
                         'lamp':(.62,.62),'pillar':(1.12,1.12),'banner':(1.08,.48),
                         'candle':(.86,.86),'anvil':(1.42,.94)}.get(kind,(1.78,1.17))
            solids.append([x,z,width,depth,1.25])
        if kind in ('lamp','forge','fire','candle'):
            lights.append([x,2.13,z+.34,'ff7631' if kind in ('fire','forge') else 'ffcc83'])
    return nodes,dict(rows=rows,services=services,props=props,solids=solids,lights=lights)
