"""Deterministic field scenery. One mesh per prefab. Doors and cloth face +Z."""
from math import cos, sin, tau
from random import Random
from landmarks import (OUT, Part, pack, beam, vine, tint, BASE, DARK, EDGE, GOLD,
                       HONEY, INK, IRON, JADE, LEAF, LIGHT, LIME, OAK, RED, STONE, WOOD)

DYES = [JADE,'b85933','5c7792','8b303c','703664']


def stakes(biome):
    g=Part()
    rng=Random(753+biome)
    for i in range(-5,6):
        x,z=i*.41,.17*cos(1.62*i)
        h=rng.uniform(1.45,2.43)+.43*(i%4==0)
        c=tint([OAK,'a8562c','777a7f',WOOD,'3f3030'][biome],rng.uniform(.76,1.17))
        g.post(c,x,z,.223,h+1.5,-1.72,7,.185)
        g.post(IRON if biome in (3,4) else HONEY,x,z,.184,.52,h-.22,7,.012)
        for y in (.68,1.18):
            g.post(GOLD if biome==1 else DARK,x,z,.227,.084,y,7)
        if biome==2:
            g.post('dfeaea',x,z,.147,.38,h-.07,7,.008)
        if biome==4 and i%2:
            g.box(IRON,x,1.9,z,.092,1.3,.12,.58*(1 if i<0 else -1))
    for y in (.58,1.09):
        g.box(DARK,0,y,.365,4.6,.19,.17,.02)
    for s in (-1,1):
        beam(g,WOOD,(s*2.1,1.23),(s*.5,.09),.53)
        if biome==0: vine(g,s*1.25,1.83,.54,8)
    for x in (-.47,.47):g.post(WOOD,x,.55,.047,2.95,0,6)
    g.box(GOLD,0,2.78,.55,1.25,.075,.086)
    g.box(DYES[biome],0,2.12,.55,1.01,1.26,.088)
    g.stud(DYES[biome],0,1.49,.55,.47)
    g.stud(GOLD,0,2.11,.62,.345)
    g.stud(INK,0,2.11,.68,.236)
    for i in range(biome+1):
        g.stud(LIGHT,(i-biome/2)*.168,1.61,.632,.055)
    return g


def footing(g, width, depth):
    # Sink individual courses into the sloping banks under occupied lots.
    for layer in range(4):
        for i in range(5):
            g.box(tint(BASE,.8+.09*((layer+i)%4)),(i-2)*width*.2,-.22-layer*.47,
                  0,width*.199,.48,depth+.06*sin(layer+i))


def inn(ruin):
    g=Part()
    footing(g,4.24,3.4)
    g.box(BASE,0,.03,0,4.28,.56,3.4)
    for s in (-1,1):
        for z in (-1.32,1.33):
            g.post(WOOD,1.86*s,z,.18,3.1 if s>0 or not ruin else 1.4,-.16,6)
    g.box(DARK,0,1.53,-1.32,3.7,2.69,.24)
    for i in range(10):
        h=2.41 if i<4 or not ruin else (.35,.8,.65,1.0,1.3,1.7)[i-4]
        for s in (-1,1):
            g.box(tint(OAK,.6+.24*(i%2)),s*1.84,.32+h/2,-1.2+i*.26,.15,h,.25)
    for i in range(5):
        g.box(STONE,-1.42,.55+.49*i,.95,1.0,.47,.5)
        if ruin and i>=1: break
    for side in (-1,1):
        beam(g,DARK,(0,4.17),(side*2.19,2.54),1.33,.2,.22)
        for i in range(8):
            if ruin and side<0 and i>0:continue
            for k in range(6):
                if ruin and i in (4,6) and k>2: continue
                roof = ['374956','4c6172','394c5e'][(i+k)%3]
                g.box(roof,side*(.14+i*.28),4.19-i*.208,k*.60-1.52,.42,.14,.67,-side*.62)
    g.box(OAK,0,4.37,0,.25,.25,3.88)
    if ruin:
        g.box(DARK,.73,.93,1.56,2.55,.22,.23,-.61)
        for i in range(11):
            g.egg((BASE,STONE,EDGE)[i%3],-.5+i*.21,.26,1.73+.25*sin(i),.25,.19,.28,5)
        for x in (-1.66,-.94,1.63):vine(g,x,2.81,1.65,9)
    else:
        g.box('b89160',0,1.51,1.33,3.6,2.44,.17)
        g.door(-.46,1.45,.63)
        g.window(1.09,1.56,1.48,.34)
        g.lantern(-1.57,1.32,1.68)
        g.box(STONE,1.05,3.7,-.79,.53,1.96,.61)
        g.box(BASE,1.05,4.61,-.79,.7,.22,.83)
    return g


def tent():
    g=Part()
    footing(g,4.36,4.25)
    for i in range(12):
        g.box(tint(OAK,.58+.09*(i%3)),0,-.015,(i-5.5)*.36,4.38,.11,.35)
    for s in (-1,1):
        for i in range(6):
            c=(RED,'82313b','963947')[i%3]
            g.box(c,s*1.04,1.26,i*.59-1.49,3.29,.1,.62,-s*.86)
        beam(g,OAK,(s*2.19,0),(0,2.71),1.69,.12,.14)
        g.box(GOLD,s*.66,1.56,1.75,.087,2.43,.088,s*.46)
        g.post(DARK,s*1.88,1.92,.1,.59)
    g.box(WOOD,0,2.57,0,.17,.16,4.07)
    g.box(DARK,0,1.06,-1.43,1,1.96,.13)
    g.barrel(-1.51,1.82)
    g.crate(1.09,1.67,w=.81)
    g.lantern(.98,1.16,1.7)
    return g


def goal(key):
    g=Part()
    if key in ('ember','fire'):
        for i in range(11):
            a=tau*i/11
            g.egg([BASE,STONE,EDGE][i%3],.7*cos(a),.13,.7*sin(a),.24,.18,.19,6)
        for i in range(4):
            g.box(OAK,0,.15+i*.08,i*.15-.24,1.07,.14,.19,(-1)**i*.28)
        if key=='fire':
            for x,y,z in [(-.26,.78,.07),(.27,.95,.04),(.02,1.31,-.21),(0,.73,.28)]:
                g.post('ff702a',x,z,.28,y,.21,6,.009)
                g.post('ffdf74',x,z+.12,.19,y*.7,.26,5,.008)
    elif key in ('signal','mast'):
        g.post(BASE,0,0,.42,.32)
        g.post(WOOD,0,0,.09,2.59)
        g.egg(GOLD,0,2.63,0,.15,.18,.15,6)
        if key=='signal':
            for i in range(7):
                g.box(JADE,i*.17+.16,2.1+sin(i)*.09,.074,.2,.75-i*.044,.073,.05)
            g.stud(GOLD,.51,2.13,.15,.18)
        else:g.post(HONEY,0,0,.158,.51,.37)
    elif key in ('broken','mended'):
        g.box(WOOD,0,.56,0,1.5,.22,.69)
        for i in (-1,1):
            g.post(OAK,.59*i,0,.11,.81)
        g.box(HONEY,0,.87,0,1.61,.17,.53,.34 if key=='broken' else 0)
        g.stud(IRON,0,.57,.36,.16)
    elif key in ('cage','opened'):
        for i in range(5):
            g.post(IRON,i*.23-.46,-.44,.032,1.12)
            if key=='cage':g.post(IRON,i*.23-.46,.44,.032,1.12)
            for s in (-1,1): g.post(IRON,s*.46,i*.23-.46,.032,1.12)
        for y in (.11,1.12): g.box(WOOD,0,y,0,1.12,.14,1.12)
        if key=='cage':g.stud(GOLD,0,.6,.49,.19)
    elif key=='case':
        g.crate(0,0)
        g.box(JADE,0,.99,0,.26,.052,.93)
        g.stud(GOLD,0,.51,.53,.14)
    else:
        g.post(STONE,0,0,.54,.21)
        g.box(BASE,0,.71,0,.82,1.1,.41)
        for i in range(4): g.box(GOLD,0,.48+i*.16,.24,.46,.036,.06)
        g.lantern(0,1.22,0)
    return g


def models():
    for i in range(5): yield 'stockade'+str(i),stakes(i)
    yield 'inn',inn(False)
    yield 'shell',inn(True)
    yield 'camp',tent()
    for key in ('ember','fire','mast','signal','broken','mended','cage','opened','case','stone'):
        yield key,goal(key)


def asset():
    return pack('Roadside',[(name,model,((i%5)*7,0,(i//5)*7),0) for i,(name,model) in enumerate(models())])


if __name__=='__main__':
    (OUT/'roadside.glb').write_bytes(asset())
