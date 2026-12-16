"""Author the 28 regional landmarks in metres, Y up, facade towards +Z.
Run python3 -B tools/landscapes_c/vistas.py from the project directory.
"""
from math import cos, pi, sin, tau
from landmarks import (Part, pack, OUT, beam, compass, candles, tint, DARK, WOOD, OAK,
                       HONEY, BASE, STONE, EDGE, LIME, IRON, GOLD, LIGHT, JADE, RED,
                       INK, SLATE, SNOW, BRONZE, CRYSTAL, VOID, AMETHYST, OCHRE, INDIGO)

WIND, SALT, SAND, TEAL = '26968d', 'eb7258', 'f4c687', '1c5966'
ICE, GLASS, FROST = '4a8bae', '8ce6f3', 'c7f6ff'
WINE, ASH, EMBER, COPPER = '7e243f', '504657', 'ff7635', 'c58345'
GLOOM, PRISM, SPARK, NIGHT = '312340', '8756b8', 'ff95be', '181c34'
SIGNS = (-1, 1)


def crystal(g, c, x, y, z, r, h, lean=0):
    g.ring(c, [(y,r*.56,r*.56), (y+.72*h,r,r,lean*.67,0),
               (y+h,.016,.018,lean,0)], 5, x, z)


def step(g, c, y, r, thickness=.22, n=8):
    g.post(c, 0, 0, r, thickness, y, n, r*.96)


def band(g, c, x, y, z, r, height=.1):
    g.post(c, x, z, r, height, y, 8)


def wheel(g, x, y, z, r, color=OAK, n=10):
    for i in range(n):
        t = i*tau/n
        u, v = x+r*cos(t), y+r*sin(t)
        beam(g, color, (x,y), (u,v), z, .085, .094)
        beam(g, BRONZE, (u,v), (x+r*cos(t+tau/n),y+r*sin(t+tau/n)), z, .14, .2)
    g.stud(GOLD, x, y, z+.13, .17)


def relief(g, c, points, depth, z):
    slab = Part()
    slab.panel(c, points, depth, c)
    for color, verts in slab.faces.items():
        g.faces[color].extend(((u,v,w+z),n) for (u,v,w),n in verts)


# II. Desert, salt workings and blue-glazed masonry.
def sundial(g):
    step(g, OCHRE, 0, 2.18, .28)
    step(g, SAND, .28, 1.72, .25)
    step(g, TEAL, .53, 1.48, .12, 12)
    g.post(OCHRE, 0, 0, .62, 1.98, .62, 6, .27)
    band(g, GOLD, 0, 1.38, 0, .55)
    g.hoop(GOLD, 0, 2.87, 1.5, 1.5, .17, 0, 360, 18)
    for i in range(12):
        t = tau*i/12
        x, y = cos(t), sin(t)
        beam(g, SAND, (x*1.48,2.87+y*1.48), (x*1.78,2.87+y*1.78), 0, .15)
    beam(g.moving, GOLD, (0,2.87), (1.68,4.44), .07, .12)
    g.stud(TEAL, 0, 2.87, .09, .61)
    compass(g, 0, 2.87, .17, .67)
    for s in SIGNS:
        crystal(g, SAND, s*1.21, .53, .29, .22, .82, s*.15)


def echo(g):
    for s in SIGNS:
        for i in range(7):
            y = i*.51
            w = .82+.21*sin(1.3*i+s)
            x = s*(1.33+.16*sin(i)-max(0,i-3)*.26)
            g.ring([BRONZE, OCHRE, 'ac5233', SAND][i%4],
                   [(y,w,.89),(y+.54,w*.93,.82,.1*s,0)], 6, x, 0)
    g.box(OCHRE, 0, 3.52, 0, 1.42, .43, 1.21, -.16)
    for i in range(-2,3):
        h = 1.68+.31*abs(i)
        g.post(DARK, i*.32, .94, .029, 3.68-h, h, 4)
        g.post(GOLD, i*.32, .94, .14, .27, h-.27, 8, .061)
        g.stud(WIND, i*.32, h-.37, .94, .094)


def caravan(g):
    g.box(WOOD, 0, .81, 0, 3.52, .25, 1.91)
    for z in (-1,1):
        for x in (-1.07,1.07):
            wheel(g, x, .68, z, .62)
    for i in range(6):
        x = (i-2.5)*.61
        c = INDIGO if i%2 else WIND
        for j in range(7):
            t = pi*(j+.5)/7
            y, z = 1.6+1.09*sin(t), 1.1*cos(t)
            g.box(c, x, y, z, .62, .44*abs(cos(t))+.124, .44*sin(t)+.14)
        g.box(c, x, 1.44, 1.09, .606, .47, .097)
        g.stud(GOLD, x, 1.38, 1.17, .127)
    for s in SIGNS:
        g.box(OAK, s*1.65, 1.25, 0, .19, .93, 2.31)
        g.lantern(s*1.64, 1.62, 1.21)
    g.crate(-.73, 1.68, 0, .97)
    g.barrel(.46, 1.58, 0)
    for i in (-1,0,1):
        g.box(GOLD, i*.61, 2.94, 0, .064, .7, .079)
        g.hoop(GOLD, i*.61, 3.34, .28, .28, .084, 118, 420, 11)


def split_sun(g):
    for i in range(4):
        g.box((OCHRE, SAND)[i%2], 0, .12+i*.24, 0, 4.33-i*.47, .24, 3.17-i*.43)
    for s in SIGNS:
        x = 1.25*s
        g.post(BRONZE, x, 0, .75, 2.71, .8, 4, .52)
        g.post(SAND, x, 0, .52, .99, 3.51, 4, .02)
        for y in (1.06, 3.24):
            band(g, TEAL, x, y, 0, .72, .18)
        g.hoop(GOLD, .14*s, 2.81, 1.27, 1.27, .41, -84 if s==1 else 96,
               84 if s==1 else 264, 11)
        for y in (1.64, 2.18, 2.72):
            g.stud(LIGHT, x, y, .54, .17)
        candles(g, .84*s, 1.19, .49)


def aqueduct(g):
    for x in [-1.89,0,1.89]:
        g.box(OCHRE, x, .89, 0, .64, 1.78, 1.09)
        g.box(SAND, x, 1.74, 0, .84, .25, 1.29)
        g.box(BRONZE, x, .18, 0, .86, .36, 1.34)
    for x in (-.945,.945):
        g.arch(SAND, x, 1.74, 0, .94, .41, 1.08, 11)
        g.stud(TEAL, x, 2.63, .59, .19)
    g.box(OCHRE, 0, 2.93, 0, 4.52, .43, 1.31)
    g.box(WIND, 0, 3.16, 0, 4.57, .052, .92)
    for s in SIGNS:
        g.box(SAND, 0, 3.27, s*.61, 4.61, .35, .24)
        for i in range(-4,5):
            g.stud(TEAL, .5*i, 2.99, s*.69, .13)


def salt_pit(g):
    for s in SIGNS:
        for x in (1.88,1.48):
            g.box(WOOD, s*x, 1.37, 0, .27, 2.88, .54, -s*.097)
        beam(g, OAK, (s*1.81,1.46), (s*.66,2.8), .17, .27)
    g.box(OAK, 0, 2.83, 0, 4.5, .37, .69)
    for i in range(-3,4):
        crystal(g, SALT if i%2 else SAND, i*.6, 2.89, 0, .31, .84+.39*cos(i*2), i*.09)
    for i in range(5):
        g.box(DARK, 0, .067, i*.51, 2.3, .13, .17)
    for s in SIGNS:
        g.box(IRON, s*.81, .16, 1, .11, .12, 2.48)
        g.lantern(s*1.1, 2.08, .56)
    g.box(OAK, 0, .62, .58, 1.76, .79, 1.28)
    for i in range(7):
        crystal(g, SALT if i%3 else LIGHT, sin(3*i)*.68, .91, .6+cos(i)*.39, .22,
                .58+.34*cos(i*5), .17*sin(i))
    g.box(IRON, 0, .87, .58, 1.87, .13, 1.33)


def glasshouse(g):
    step(g, BRONZE, 0, 2.07, .31)
    step(g, SAND, .31, 1.86, .19)
    for i in range(8):
        t = i*tau/8
        x,z = 1.36*sin(t),1.36*cos(t)
        g.post(TEAL, x,z,.23,2.45,.46,6,.158)
        band(g, GOLD, x,2.71,z,.24,.19)
    crystal(g, CRYSTAL, 0, .48, 0, .86, 2.29)
    step(g, OCHRE, 2.89, 1.74, .28)
    g.post(WIND, 0, 0, 1.81, 1.23, 3.14, 8, .27)
    for i in range(8):
        t = i*tau/8
        g.ring(GOLD, [(3.16,.083,.083,1.71*sin(t),1.71*cos(t)),
                       (4.44,.051,.051,.26*sin(t),.26*cos(t))], 4)
    step(g, GOLD, 4.39, .38, .14)
    crystal(g, LIGHT, 0, 4.47, 0, .15, .55)


# III. Wind, fractured ice and coal-fired mountain workshops.
def wind_pass(g):
    for s in SIGNS:
        for i in range(3):
            g.egg(SLATE if i<2 else SNOW, s*1.42, .21+i*.38, 0,
                  .9-i*.21, .34, .66-i*.11, 6)
        g.post(OAK, 1.42*s, 0, .174, 3.86-.39*s, 0, 7, .114)
        g.box(WOOD, s*1.42, 3.17-.39*s, 0, 1.07, .164, .24)
        g.lantern(s*1.87, 2.48-.39*s, 0)
        g.post(SNOW, s*1.42, 0, .16, .21, 3.86-.39*s, 6, .02)
    for i in range(9):
        x = (i-4)*.329
        y = 2.65+.39*x*x-.33*x
        g.box(DARK, x, y, 0, .43,.069,.079, .59*x-.26)
        relief(g, [RED,ICE,SAND][i%3],
               [(x-.15,y),(x+.15,y),(x+.11,y-.48-.17*sin(i))], .043,.061)


def glacier(g):
    for i in range(-3,4):
        x = i*.57
        g.ring(ICE if i%2 else TEAL, [(0,.57,1.32),(.64,.56,1),(.83,.42,.63)], 6, x, .02)
        crystal(g, [ICE, FROST, GLASS][i%3], x, .52, -.16, .53, 3.74-abs(i)*.58,.14*i)
        crystal(g, SNOW if i%2 else GLASS, x+.05, 0, 1.09,.31, 1.33+.66*cos(i*2),-.23)
    g.hoop(SNOW, 0, .51, 1.38, 1.68, .32, 0, 180, 10)
    for x in (-.72, -.39, .12, .5):
        g.post(FROST, x, .29, .02, .62, 1.37-.55*abs(x), 5,.14)


def watch(g):
    g.post(SLATE,0,0,1.68,2.5,0,8,1.25)
    for i in range(4):
        band(g,STONE,0,.33+i*.62,0,1.68-.11*i,.095)
    step(g,WOOD,2.42,1.74,.31)
    for i in range(8):
        t = tau*i/8
        x,z = 1.29*sin(t),1.29*cos(t)
        g.box(WOOD,x,3.36,z,.19,1.48,.19)
        g.lantern(x*.86,3.39,z*.86)
    step(g,OAK,3.94,1.81,.21)
    g.post(SNOW,0,0,1.92,1.31,4.12,8,.15)
    crystal(g,BRONZE,0,5.33,0,.12,.5)
    for x in (-.74,.74):
        g.box(TEAL,x,1.71,1.4,.64,1.56,.073)
        g.stud(GOLD,x,1.43,1.49,.24)


def diadem(g):
    for i,c in enumerate((SLATE,STONE,SNOW,ICE)):
        step(g,c,i*.32,2.33-i*.29,.32)
    for i in range(10):
        t = tau*i/10
        x,z = 1.14*sin(t),1.14*cos(t)
        crystal(g, GLASS if i%2 else FROST, x, 1.01, z, .42, 1.37+.67*(i%2), x*.46)
    for h in [1.27,1.51]:
        step(g,BRONZE,h,1.74,.11,10)
    crystal(g,ICE,0,1.56,0,.68,2.19)
    g.moving.ring(CRYSTAL, [(3.32,.035,.035),(4.28,.46,.46),(5.13,.035,.035)],6)


def viaduct(g):
    for s in SIGNS:
        g.box(SLATE,s*1.83,.93,0,.74,1.86,1.61)
        g.box(STONE,s*1.83,1.86,0,.97,.18,1.81)
        g.box(WOOD,s*1.83,2.49,0,.24,1.32,1.31)
        beam(g,WOOD,(s*1.81,.92),(s*.37,1.81),.46,.25)
    g.box(WOOD,0,1.94,0,4.59,.27,1.59)
    g.box(SNOW,0,2.13,0,4.64,.14,1.78)
    for z in (-.78,.78):
        for j in range(9):
            x = (j-4)*.49
            g.box(HONEY,x,2.63+.083*x*x,z,.58,.08,.09,x*.14)
            g.post(GLASS,x,z,.012,.68+.33*cos(j*2),1.17-.33*cos(j*2),5,.153)
        g.box(OAK,0,2.43,z,.18,.84,.16)


def furnace(g):
    g.post(SLATE,0,0,1.83,1.51,0,8,1.52)
    g.post(IRON,0,0,1.54,1.36,1.51,8,.85)
    g.post(SLATE,0,0,.86,1.35,2.87,8,.64)
    for y,r in [(.24,1.93),(1.47,1.71),(2.78,1.03),(4.16,.87)]:
        band(g,COPPER,0,y,0,r,.16)
    g.box(INK,0,.69,1.58,1.6,1.38,.38)
    g.arch(EDGE,0,.87,1.76,.73,.29,.39,8)
    for j in range(-3,4):
        crystal(g,LIGHT if j%2 else EMBER, j*.18, .07, 1.86,.174,
                1.06-.061*j*j,.114)
    for x in (-.48,-.16,.16,.48):
        g.box(IRON,x,.59,1.98,.091,1.18,.083)
    for s in SIGNS:
        g.box(SNOW,s*1.64,.14,.64,1.07,.29,1.24)


def telescope(g):
    step(g,SLATE,0,2.11,.37)
    step(g,SNOW,.37,1.83,.13)
    for s in SIGNS:
        g.box(WOOD,0,1.29,s*.49,.38,1.69,.31)
        beam(g,BRONZE,(s*.99,.44),(0,1.89),.43,.22)
    g.hoop(GOLD,0,2.26,1.21,1.21,.109,0,360,24)
    for i in range(3):
        lo = i*1.17-1.64
        g.moving.rod([OAK,TEAL,INDIGO][i],(lo,2.26+lo*.56),(lo+1.24,2.26+(lo+1.24)*.56),
              .25+.11*i,.29+.11*i,10)
        g.moving.rod(GOLD,(lo,2.26+lo*.56),(lo+.12,2.26+(lo+.12)*.56),.34+.11*i,.36+.11*i,10)
    g.moving.rod(GOLD,(1.89,3.32),(2.1,3.436),.61,.66,12)
    g.moving.rod(GLASS,(2.09,3.43),(2.18,3.48),.59,.56,12)
    g.stud(GOLD,0,2.26,.56,.34)
    g.stud(TEAL,0,2.26,.61,.18)


# IV. The city trades below the cathedral, with mechanisms facing the waterways.
def kiln(g):
    for i, h in enumerate([2.44,4.16,3.38]):
        x = (i-1)*1.22
        g.post(ASH,x,0,.68,h,0,8,.49)
        for j in range(4):
            band(g,BRONZE,x,h*(.11+j*.28),0,.71-.06*j,.118)
        band(g,STONE,x,h,0,.69,.27)
        band(g,INK,x,h+.27,0,.53,.028)
        for j in range(-1,2):
            crystal(g,EMBER if j else LIGHT,x+j*.21,h+.27,0,.16,.33+.28*(j==0),.16)
    g.box(IRON,0,.38,0,4,.76,2.17)
    for i in range(-3,4):
        g.box(COPPER,i*.55,.41,1.09,.32,.34,.12)
        g.stud(EMBER,i*.55,.39,1.15,.17)


def sluice(g):
    for s in SIGNS:
        x = 1.82*s
        g.box(ASH,x,1.52,0,.65,3.04,1.63)
        for y in (.27,2.1,2.94):
            g.box(EDGE,x,y,0,.88,.23,1.78)
        g.lantern(x,2.26,.97)
    g.box(WOOD,0,2.96,0,4.59,.37,.69)
    for i in range(-4,5):
        g.box(SLATE,i*.33,1.49,0,.18,2.76,.27)
    g.box(TEAL,0,.09,.56,3.1,.17,2.43)
    wheel(g.moving,-.13,1.65,1.12,1.38, OAK,12)
    for i in range(12):
        t = tau*i/12
        g.moving.box(WOOD,1.45*cos(t)-.13,1.65+1.45*sin(t),1.09,.24,.48,.64,t)
    g.box(IRON,0,1.65,1.57,3.77,.19,.22)
    g.stud(BRONZE,-.13,1.65,1.73,.23)


def masks(g):
    for x in (-1.77,1.77):
        g.post(WOOD,x,0,.117,3.53,0,6)
        g.post(GOLD,x,0,.21,.44,3.53,6,.01)
        g.lantern(x,1.76,.31)
    g.box(OAK,0,3.18,0,4.1,.17,.21)
    for i in range(-3,4):
        x = i*.59
        c = WINE if i%2 else 'ce985f'
        g.box(c,x,3.01,0,.586,.16,1.96)
        relief(g,c,[(x-.29,3.07),(x+.29,3.07),(x,2.59)],.066,.89)
    g.box(WOOD,0,.55,.06,3.72,1.1,1.73)
    g.box(WINE,0,.66,.96,2.19,.96,.068)
    for x in (-.84,0,.84):
        g.stud(GOLD,x,.76,1.04,.16)
    for i in range(-1,2):
        x, y = i*1.04,1.88-.17*abs(i)
        c = [GOLD, LIME, TEAL][i+1]
        g.box(OAK,x,1.28,0,.085,1.03,.072)
        relief(g,c,[(x-.44,y+.35),(x,y+.21),(x+.44,y+.35),
                    (x+.31,y-.18),(x,y-.55),(x-.31,y-.18)],.098,.11)
        for s in SIGNS:
            g.box(INK,x+.18*s,y+.016,.24,.23,.12,.072,.44*s)
        g.stud(RED,x,y+.23,.246,.091)


def throne(g):
    for i in range(3):
        g.box([BASE,EDGE,WINE][i],0,.14+.28*i,0,4.39-i*.62,.28,3.54-i*.45)
    g.box(ASH,0,2.37,-.62,2.23,3.45,.53)
    g.box(WINE,0,2.69,-.32,1.75,2.52,.19)
    g.box(GOLD,0,1.19,0,2.15,.76,1.94)
    g.box(RED,0,1.62,.29,1.72,.23,1.55)
    for s in SIGNS:
        x = 1.09*s
        g.box(BRONZE,x,1.69,.27,.25,.91,1.69)
        g.post(GOLD,x,-.54,.23,3.88,.81,6,.145)
        g.stud(GOLD,x,2.11,1.16,.28)
        crystal(g,LIGHT,x,4.39,-.54,.22,.84)
    g.hoop(GOLD,0,3.43,1,1,.14,0,180,12)
    compass(g,0,3.28,-.14,.56)
    for s in SIGNS:
        candles(g,s*1.76,1.14,.28)


def archive(g):
    g.box(DARK,0,1.73,-.43,3.96,3.46,.46)
    for i in range(4):
        g.box(OAK,0,.17+i*1.04,0,4.38,.18,1.28)
    for x in (-1.98,0,1.98):
        g.box(WOOD,x,1.71,0,.22,3.42,1.16)
    for i in range(3):
        for j in range(-6,6):
            y, x = .26+i*1.04, (j+.5)*.32
            height = .61+.23*cos(j*17+i)
            g.box([WINE,TEAL,INDIGO,BRONZE][(j+i)%4],x,y+height/2,.32,.25,height,.48)
            g.box(GOLD,x,y+.14,.58,.21,.045,.05)
    for x in (-1.81,1.81):
        g.box(RED,x,2.3,.68,.44,1.69,.058)
        g.stud(GOLD,x,1.87,.76,.19)
    g.box(EDGE,0,3.54,0,4.47,.31,1.44)
    g.stud(BRONZE,0,3.58,.73,.58)
    g.stud(RED,0,3.58,.79,.44)
    candles(g,-.53,1.17)
    candles(g,.49,1.31)


def smelter(g):
    for x in (-1.82,1.82):
        g.box(IRON,x,1.94,0,.47,3.88,.79)
        for y in (.21,1.72,3.67):
            g.box(COPPER,x,y,0,.68,.24,.91)
        g.box(IRON,x,2.39,0,1.25,.21,.27)
    g.box(BASE,0,3.84,0,4.51,.38,.86)
    for s in SIGNS:
        beam(g,IRON,(s*.71,3.91),(s*.91,2.5),.2,.144)
        for j in range(3):
            g.stud(COPPER,s*(.77+.062*j),3.59-j*.49,.3,.117)
    g.post(IRON,0,0,.79,1.12,1.49,10,1.23)
    band(g,COPPER,0,2.56,0,1.27,.15)
    band(g,EMBER,0,2.71,0,1.11,.059)
    g.box(BRONZE,0,2.48,.97,.71,.39,.99)
    g.box(LIGHT,0,1.49,1.45,.32,2.41,.22)
    g.box(IRON,0,.24,1.34,2.56,.48,1.23)
    g.box(EMBER,0,.51,1.34,2.32,.09,1.03)


def rose(g):
    g.box(ASH,0,1.92,-.36,3.78,3.84,1.05)
    relief(g,ASH,[(-1.89,3.84),(0,5.56),(1.89,3.84)],.48,-.36)
    g.post(STONE,0,0,2.18,.41,0,8)
    for s in SIGNS:
        g.box(STONE,s*1.88,2.03,0,.48,4.07,1.44)
        crystal(g,SLATE,s*1.88,3.87,0,.48,1.46)
        beam(g,EDGE,(s*2.16,3.77),(0,5.6),.3,.16)
        candles(g,s*1.23,.91,.41)
    g.hoop(GOLD,0,2.83,1.52,1.52,.129,0,360,24)
    for i in range(12):
        t = i*tau/12
        x,y = .89*cos(t),2.83+.89*sin(t)
        g.box([RED,GOLD,ICE][i%3],x,y,.23,.68,.35,.14,t)
        g.stud(LIGHT if i%2 else GLASS,x,y,.34,.184)
    g.stud(GOLD,0,2.83,.37,.49)
    g.stud(SPARK,0,2.83,.44,.28)


# V. Interrupted shapes, hovering islands, violet veins and monumental faces.
def shard(g, c, x, y, z, r, h):
    g.ring(c, [(y-h*.5,.018,.018), (y,r,r), (y+h*.5,.018,.018)], 5, x, z)


def fracture(g):
    for i in range(3):
        step(g,[GLOOM,PRISM,NIGHT][i],i*.24,2.29-.31*i,.24,6)
    for s in SIGNS:
        for j in range(3):
            t = (38*j+9)*pi/180
            x,y = s*(1.72*cos(t)+.24),2.64+1.59*sin(t)
            g.box(GLOOM,x,y,0,.58,.99,.74,s*t)
            g.box(PRISM,x,y,.38,.31,.89,.071,s*t)
            g.stud(SPARK,x,y,.46,.12)
        crystal(g,VOID,s*1.62,.4,0,.53,2.52,s*.44)
        shard(g,AMETHYST,s*.78,1.34,.46,.21,.81)
    shard(g.moving,PRISM,0,2.74,0,.59,2.19)
    shard(g.moving,SPARK,0,2.81,.58,.22,.93)


def labyrinth(g):
    step(g,NIGHT,0,2.29,.32)
    step(g,PRISM,.32,2.09,.12)
    for s in SIGNS:
        g.box(GLOOM,1.67*s,1.44,0,.61,2.12,.78)
    for i in range(4):
        r = 1.89-.41*i
        t = 45+90*i
        g.moving.hoop([GLOOM,COPPER,PRISM,AMETHYST][i],0,2.47,r,r,.24,t,t+302,21)
        a = t*pi/180
        g.moving.stud(SPARK,(r-.11)*cos(a),2.47+(r-.11)*sin(a),.18,.133)
    shard(g,GLASS,0,2.47,0,.26,.81)


def covenant(g):
    for s in SIGNS:
        g.post(GLOOM,1.71*s,0,.61,3.86,0,5,.39)
        for y in (.31,2.48,3.65):
            band(g,BRONZE,s*1.71,y,0,.62)
        shard(g,SPARK,s*1.71,4.28,0,.28,.7)
        for i in range(4):
            g.hoop(COPPER,(1.64-.35*i)*s,3.01-.19*i,.24,.17,.059,0,360,9)
        g.box(VOID,s*.74,.56,.79,1.37,1.12,1.32,s*.093)
        g.box(PRISM,s*.74,1.17,.79,1.43,.13,1.42,s*.093)
        candles(g,s*.96,1.14,1.32)
    shard(g.moving,AMETHYST,0,1.99,.64,.23,.93)


def riven(g):
    for i in range(3):
        step(g,[VOID,PRISM,NIGHT][i],i*.28,2.3-i*.28,.28)
    for i in range(-3,4):
        x = i*.49
        h = 4.72-abs(i)*.53
        crystal(g,GLOOM,x,.56,-.72,.46,h,x*.31)
        shard(g,SPARK if i%2 else AMETHYST,x*1.18,h*.82,-.3,.13,.88)
    g.box(VOID,0,1.22,0,2.64,.83,1.89)
    g.box(PRISM,0,1.71,0,2.71,.18,1.91)
    for s in SIGNS:
        g.ring(NIGHT,[(.81,.47,.41),(2.19,.32,.31)],5,s*1.19,.63)
        shard(g,SPARK,s*1.18,2.53,.63,.25,.68)
    g.hoop(GOLD,0,3.42,1.01,1.01,.12,0,360,18)
    g.stud(GLOOM,0,3.42,.07,.62)
    g.stud(AMETHYST,0,3.42,.14,.34)


def islands(g):
    step(g,NIGHT,0,2.23,.32)
    for i,(x,y,z,r) in enumerate([(-1.49,1.8,.33,.89),(.24,3.41,-.31,1.33),
                                   (1.71,1.35,.61,.78),(-.33,1.02,1.21,.68)]):
        g.moving.ring(GLOOM,[(y-r,.04,.05),(y-.28*r,r,r),(y,r*.89,r*.89)],6,x,z)
        g.moving.post(PRISM,x,z,r*.94,.108,y,6,r*.86)
        for side in SIGNS:
            crystal(g.moving,AMETHYST if i%2 else '615baa', x+r*side*.31, y+.03,z,.19,
                    r*(1+.42*side),side*.16)
    for i in range(4):
        shard(g.moving,SPARK,.11+.3*i,1.33+i*.33,.56,.081,.21)


def veins(g):
    step(g,NIGHT,0,2.32,.28)
    shard(g,PRISM,0,2.34,0,1.23,4.61)
    shard(g,SPARK,0,2.41,.89,.36,2.18)
    for s in SIGNS:
        for i in range(3):
            x = s*(1.82-.49*i)
            h = 1.59+.99*i
            z = -.72+i*.77
            rows = [(0,.43,.41),(.43*h,.36,.33,s*.34,0),
                    (.79*h,.28,.29,s*.19,0),(h,.04,.04,-s*.43,0)]
            g.ring(GLOOM,rows,6,x,z)
            g.ring(AMETHYST,[(a,b*.34,c*.38,*offset) for a,b,c,*offset in rows],
                   5,x,z+.24)


def titan(g):
    for i in range(3):
        step(g,[GLOOM,COPPER,NIGHT][i],i*.31,2.31-.21*i,.31)
    g.ring('5a5067',[(1.31,.66,.74),(2.79,1.25,1.01),(4.48,1.35,1.18),
                     (4.83,.92,.89)],8)
    g.box(BASE,0,2.32,1.06,.36,1.18,.58)
    g.box(NIGHT,0,1.67,.96,.72,.098,.14)
    for s in SIGNS:
        g.box(AMETHYST,s*.59,2.93,.963,.62,.13,.29,.21*s)
        g.box(SLATE,s*.6,3.19,1.02,1.18,.29,.37,.21*s)
        g.box(IRON,s*.83,2.28,.86,.48,.92,.34,-.43*s)
        g.box(GOLD,s*1.27,3.17,0,.21,2.38,1.06,.076*s)
        shard(g,COPPER,s*1.74,3.47,.04,.44,2.93)
        shard(g,AMETHYST,s*1.76,3.51,.53,.21,1.68)
    band(g,BRONZE,0,4.12,0,1.49,.19)
    g.stud(GOLD,0,4.13,1.37,.67)
    g.stud(SPARK,0,4.13,1.44,.41)


REGIONS = [
    [sundial, echo, caravan, split_sun, aqueduct, salt_pit, glasshouse],
    [wind_pass, glacier, watch, diadem, viaduct, furnace, telescope],
    [kiln, sluice, masks, throne, archive, smelter, rose],
    [fracture, labyrinth, covenant, riven, islands, veins, titan],
]


def build():
    pieces = []
    for act, row in enumerate(REGIONS, 1):
        for index, fn in enumerate(row):
            g = Part()
            g.moving = Part()
            fn(g)
            pieces.append((fn.__name__, g, (index*6,0,act*6), 0))
            if g.moving.faces:
                pieces.append((fn.__name__+"_moving", g.moving, (index*6,0,act*6), 0))
    return pack('Vistas', pieces)


if __name__ == '__main__':
    (OUT/'vistas.glb').write_bytes(build())
