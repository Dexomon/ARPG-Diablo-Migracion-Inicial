"""Timber framing, tiled gables, chapel and city gates."""
from kit import Part, DARK, WOOD, OAK, HONEY, BASE, STONE, EDGE, LIME, IRON, GOLD, LIGHT, RED, INK, tint
from math import pi, atan2, hypot, cos, sin

# Width, depth, height to eaves, roof rise, tile and banner colours
HOUSES={
    'i0':(8,6,3.5,2.2,'663942','c45838'),
    'i1':(8,6,3.6,2.5,'325956','3d9e83'),
    'i2':(9,6,4.1,2.55,'4f455d','ad4248'),
    'i3':(8,7,4.3,3.15,'354867','456e9a'),
    'cider':(6,5,3.3,2,'843e37','ce7742'),
    'birch':(5.6,4.9,3.7,2.2,'365953','538269'),
    'loft':(6.4,5,3.4,2.1,'5c4656','a45650')
}


def house(key):
    w,d,h,r,roof,accent=HOUSES[key]
    g=Part()
    stone=key in ('i0','i3')
    plaster={'i3':'c6b496','i2':'c5926b','i0':'857574','i1':'d2a06b'}.get(key,'c4946e')
    g.box(plaster,0,h/2,-d/2,w,h,d)
    g.box(STONE,0,.255,-d/2,w+.18,.51,d+.18)
    for y in (.54,h-.16):
        g.box(WOOD,0,y,-d/2,w+.25,.19,d+.28)
    for s in [-1,1]:
        for u in (0,.5,1):
            g.box(DARK,s*w/2,h*.5,-d*u,.25,h+.02,.25)
        for u in (.36,.72):
            g.box(WOOD,s*w*u/2,h*.5,.012,.145,h,.15)
        g.box(EDGE if stone else WOOD,s*(w*.5-.55),h-.64,.05,.15,1.58,.19,-s*.77)
        g.window(s*w*.322,1.88,.08,.44 if w<7 else .61,'aee5d9' if key=='i3' else LIGHT)
        for z in [-d*.25,-d*.75]:
            g.box(DARK,s*(w*.5+.02),1.95,z,.13,1.5,1.07)
            g.box(LIGHT,s*(w*.5+.097),1.95,z,.055,1.25,.82)
            g.box(WOOD,s*(w*.5+.135),1.95,z,.092,1.3,.096)
    # Build a solid attic with overlapping courses and exposed bargeboards.
    attic=Part()
    attic.panel(plaster,[(-w*.5,h-.05),(w*.5,h-.05),(0,h+r)],d/2,WOOD)
    for color,verts in attic.faces.items():
        g.faces[color].extend(((x,y,z-d/2),n) for (x,y,z),n in verts)
    slope=atan2(r,w*.5)
    span=hypot(w*.5,r)
    for s in [-1,1]:
        for k in range(9):
            t=(k+.5)/8
            g.box(tint(roof,.91+k%3*.075),s*w*.5*t,h+r-r*t+.06,-d*.5,span/8+.12,.16,d+.99,-s*(slope-.09))
        for z in (.54,-d-.54):
            g.box(DARK,s*w*.279,h+r*.45+.07,z,span*1.16,.24,.19,-s*slope)
            g.box(HONEY,s*w*.279,h+r*.45+.1,z+.102,span*1.13,.063,.018,-s*slope)
        g.box(WOOD,s*w*.535,h-.18,-d*.5,.21,.24,d+1.08)
    g.box(DARK,0,h+r+.13,-d*.5,.33,.27,d+1.27)
    g.box(OAK,0,h,.08,w+.16,.15,.23)
    g.door(0,0,1 if w>=7 else .8)
    g.lantern(-1.36,2.08,.33)
    if key=='i3':
        for s in [-1,1]:
            x=s*(w*.5-.15)
            g.post(EDGE,x,-.91,.76,h+1.2,n=8)
            g.post(GOLD,x,-.91,.89,.2,h+1.12,8)
            g.post(roof,x,-.91,.96,2.14,h+1.27,8,.064)
            g.post(GOLD,x,-.91,.1,.43,h+3.36)
        g.box(INK,0,h+.83,.104,1.37,1.37,.18,pi/4)
        for i in range(8):
            a=i*pi/4
            g.stud(LIGHT if i%2 else '67bec1',.51*cos(a),h+.83+.51*sin(a),.263,.25)
        g.stud(GOLD,0,h+.83,.274,.35)
    else:
        g.box(WOOD,0,h+.54,.098,1.06,1.04,.2)
        g.box(LIGHT,0,h+.54,.207,.8,.75,.05)
        g.box(DARK,0,h+.54,.25,.089,.82,.08)
        g.box(DARK,0,h+.54,.26,.9,.079,.081)
        height=h+r+(.98 if key=='i0' else .32)
        g.box(STONE,-w*.3,height-1.54,-d*.57,.84,3.08,1)
        g.box(BASE,-w*.3,height,-d*.57,1.04,.24,1.14)
        if key=='i0':
            for j in range(4):g.box(EDGE,-w*.3,height-.56*j-.26,-d*.57,.87,.1,1.05)
            g.post(IRON,2.78,-2.03,.48,2.48,h-.1)
            g.post(BASE,2.78,-2.03,.59,.17,h+2.3)
    if key in ('i1','cider'):
        for j in range(11):
            g.box(accent if j%2==0 else LIME,(j-5)*w/12,h-.52,.59,w/12,.11,1.23)
            g.box(accent if j%2==0 else LIME,(j-5)*w/12,h-.66,1.18,w/12,.33,.1)
    elif key in ('i2','i3','i0'):
        for s in [-1,1]:
            x=s*(w*.5-.48)
            g.box(accent,x,h-1.04,.324,.63,1.74,.11)
            g.box(GOLD,x,h-.23,.345,.82,.076,.18)
            g.stud(GOLD,x,h-1.02,.39,.25)
    return g


def tower():
    g=Part()
    g.post(STONE,0,0,1.81,4.6,n=8)
    for y in (.4,3.18,4.56):g.post(EDGE,0,0,1.93,.22,y,8)
    for i in range(8):
        a=i*pi/4
        g.box(BASE,1.49*cos(a),4.99,1.49*sin(a),.7,.73,.72)
    g.post('485173',0,0,1.49,2.13,4.8,8,.045)
    g.post(GOLD,0,0,.054,1.33,6.89)
    g.box(RED,.52,7.82,0,1.01,.56,.054)
    return g


def portal(color,gate=True):
    g=Part()
    r=2.38 if gate else 2.05
    for s in [-1,1]:
        x=r*s
        g.box(STONE,x,1.37,0,.66,2.74,.9)
        for y in (.19,2.54):g.box(EDGE,x,y,0,.89,.32,1.15)
        g.lantern(x,1.72,.61)
        g.box(color,x,3.11,.52,.6,.79,.1)
        g.stud(GOLD,x,3.09,.61,.19)
    g.arch(EDGE,0,2.6,0,r,.58,.89,19)
    g.stud(color,0,2.6+r,.52,.54)
    if gate:
        for i in range(-5,6):
            x=i*.363
            h=2.64+((r-.22)**2-x*x)**.5
            g.box(WOOD if i%2 else OAK,x,h*.5,0,.347,h,.31)
        for y in (.46,1.96,3.26):g.box(IRON,0,y,.17,4.11,.19,.095)
        for s in [-1,1]:g.stud(GOLD,.28*s,1.33,.25,.25)
    return g


def wall(length):
    g=Part()
    g.box('716b6b',0,1.43,0,length,2.86,.97)
    for y in (.22,2.8):g.box(EDGE,0,y,0,length,.26,1.15)
    for i in range(round(length/1.5)):
        x=length*((i+.5)/round(length/1.5)-.5)
        g.box(STONE,x,3.26,0,.84,.72,1.05)
        if i%4==1:g.box(BASE,x,1.42,0,.51,2.84,1.32)
    return g
