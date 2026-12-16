"""Edran's scenery library. Build from godot-prototype with python3 -B tools/landscapes_c/landmarks.py."""
from math import atan2, cos, hypot, pi, sin, tau
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / 'tools/refuge_c'))
from kit import (Part, pack, tint, DARK, WOOD, OAK, HONEY, BASE, STONE,
                 EDGE, LIME, IRON, GOLD, LIGHT, JADE, RED, INK)

OUT = ROOT / 'assets/edran_landscapes_c'
FERN, LEAF, MOSS, WAX = '7a9c44', '43603b', '94b859', 'e0c99a'
SLATE, SNOW, BRONZE, CRYSTAL = '3b4b61', 'daebea', 'b36e40', '88f9da'
VOID, AMETHYST, OCHRE, INDIGO = '2d253e', 'c393ff', 'ce8950', '264370'


def beam(g, color, a, b, z, w=.16, d=.18):
    x, y = a
    u, v = b
    g.box(color, (x+u)/2, (y+v)/2, z, hypot(u-x, v-y), w, d, atan2(v-y, u-x))


def vine(g, x, y, z, count):
    for i in range(count):
        dx = sin(i*1.5)*.12
        g.box(LEAF, x+dx, y-i*.18, z, .06, .25, .08, dx*3)
        sign = 1 if i%2 else -1
        g.box((MOSS, FERN, LEAF)[i%3], x+dx+sign*.1, y-i*.18, z+.05,
              .19, .24, .08, sign*.8)


def candles(g, x, z, y=0):
    for dx, dz, h in [(-.16, 0, .37), (0, -.13, .55), (.13, .09, .24)]:
        g.post(WAX, x+dx, z+dz, .09, h, y, 6)
        g.post(LIGHT, x+dx, z+dz, .064, .18, y+h, 5, .008)


def compass(g, x, y, z, radius, jewel=LIGHT):
    for i in range(8):
        t = i*pi/4
        r = radius*(.9 if i%2 else 1.2)
        g.box(GOLD, x+cos(t)*r*.55, y+sin(t)*r*.55, z, r, .065, .065, t)
    g.stud(jewel, x, y, z+.046, radius*.34)


def waystone():
    g = Part()
    g.ring('495753', [(0, 1.16, .82), (.6, .9, .61), (2.68, .65, .38, -.22, 0),
                      (3.14, .27, .25, -.42, 0)], 7)
    g.ring(LEAF, [(2.69, .67, .4, -.22, 0), (3.2, .29, .26, -.42, 0)], 7)
    compass(g, -.16, 2.01, .49, .5, CRYSTAL)
    for s in (-1, 1):
        # Branching, partially exposed roots clinging to the standing stone.
        for i in range(3):
            g.ring((WOOD, OAK, DARK)[i], [(0, .35, .42, s*(1.5-i*.24), i*.42),
                    (.49, .23, .28, s*.89, i*.37), (.91+i*.21, .16, .15, s*.72, .46),
                    (1.53+i*.23, .025, .026, s*(.33+i*.21), .41)], 6)
        g.egg(LEAF, s*.93, .36, .72, .49, .22, .43, 6)
    vine(g, -.54, 2.83, .43, 9)
    return g


def stile():
    g = Part()
    for x in [-1.54, -.05, 1.38]:
        g.post(WOOD, x, 0, .17, 1.44, 0, 6, .135)
        g.post(HONEY, x, 0, .19, .12, 1.16, 6)
        vine(g, x, 1.21, .22, 6)
    for y in [.48, .99]:
        g.box(OAK, 0, y, .12, 3.6, .19, .14, -.058)
    g.box(WOOD, -.83, .67, -.17, 1.68, .18, .1, -.6)
    g.post(WOOD, 1.37, 0, .096, 1.22, 1.27, 6)
    g.box(HONEY, 1.37, 2.15, 0, 1.18, .11, .14, .12)
    g.lantern(.95, 1.49, 0)
    return g


def niche():
    g = Part()
    g.box(BASE, 0, 1.35, -.31, 3.95, 2.7, 1.18)
    for row in range(2):
        for col in range(3):
            x, y = (col-1)*1.23, .74+row*1.23
            g.box(INK, x, y-.18, .29, 1.05, .75, .12)
            g.arch(STONE, x, y, .38, .5, .18, .35, 7)
            for s in [-1, 1]:
                g.box(STONE, x+s*.5, y-.26, .38, .18, .54, .36)
            g.box(EDGE, x, y-.52, .45, 1.3, .15, .64)
            if (row+col)%2:
                g.ring('ab8261', [(y-.44, .14, .14), (y-.2, .24, .24),
                                  (y+.02, .12, .12), (y+.07, .16, .16)], 7, x, .51)
            else:
                candles(g, x, .51, y-.44)
    g.box(EDGE, 0, 2.71, -.11, 4.2, .19, 1.75)
    g.box(LEAF, 0, 2.84, -.13, 4.02, .14, 1.6)
    for i, count in enumerate([9, 4, 2, 8, 13]):
        vine(g, -1.83+i*.91, 2.86, .76, count)
    return g


def sarcophagus():
    g = Part()
    for y, w, h, d, c in [(.14, 3.27, .28, 1.69, STONE), (.61, 2.95, .78, 1.38, BASE),
                          (1.04, 3.26, .2, 1.59, EDGE), (1.24, 2.89, .24, 1.37, STONE)]:
        g.box(c, 0, y, 0, w, h, d)
    for x in (-1.25, -.85, .85, 1.25):
        g.box(BRONZE, x, .83, 0, .11, 1.14, 1.46)
    g.stud(GOLD, 0, .63, .72, .31)
    g.egg(LIME, -.96, 1.45, 0, .33, .17, .34)
    g.ring(EDGE, [(1.32, .94, .42), (1.56, .87, .27)], 8, .34, 0)
    candles(g, .94, .97)
    return g


def gable(g, w, d, h, rise, color, roof):
    g.box(color, 0, h/2, 0, w, h, d)
    g.panel(color, [(-w/2, h-.04), (w/2, h-.04), (0, h+rise)], d/2, WOOD)
    for s in [-1, 1]:
        for i in range(6):
            t = (i+.5)/5
            g.box(tint(roof, .96+(i%3)*.06), s*w*.5*t, h+rise*(1-t), 0,
                  hypot(w/2, rise)/5+.1, .15, d+.55, -s*(atan2(rise, w/2)-.081))
        for side in [-1, 1]:
            beam(g, WOOD, (0, h+rise+.08), (s*w*.61, h-rise*.22), side*(d/2+.3), .14)
            g.box(WOOD, s*w*.48, h/2, side*d*.5, .19, h, .19)
    g.box(DARK, 0, h+rise+.08, 0, .23, .19, d+.77)
    g.box(OAK, 0, h-.14, 0, w+.15, .23, d+.26)


def croft():
    g = Part()
    gable(g, 3.9, 2.92, 2.58, 1.61, 'c79968', '803b30')
    g.box(BASE, 0, .22, 0, 4, .44, 3.02)
    g.window(-.88, 1.54, 1.48, .43)
    g.window(.88, 1.54, 1.48, .43)
    g.box(WOOD, 0, 1.97, 1.5, .21, 3.97, .2)
    g.stud(LIGHT, 0, 3.17, 1.63, .29)
    for y in (3.47, 4.68):
        g.box(STONE, -1.06, y, -.48, .56, 1.12 if y<4 else .23, .64)
    g.box(BASE, -1.06, 4.36, -.48, .45, .5, .49)
    for s in [-1, 1]:
        vine(g, s*1.69, 2.43, 1.72, 11)
        g.box(OAK, s, .78, 1.78, 1.27, .33, .43)
        for i in range(5):
            g.egg(LEAF, s-.47+i*.24, .97, 1.77, .18, .16, .21, 5)
            g.egg(RED if i%2 else LIGHT, s-.47+i*.24, 1.11, 1.77, .096, .12, .078, 4)
    return g


def well():
    g = Part()
    for i in range(12):
        t = tau*i/12
        g.post(EDGE if i%3 else STONE, cos(t), sin(t), .34, 1.03, 0, 6)
    g.post(JADE, 0, 0, .85, .73)
    for s in (-1, 1):
        g.box(OAK, s, 1.49, 0, .21, 2.92, .27)
        beam(g, '6c3931', (0, 3.22), (s*1.44, 2.47), 0, .18, 1.71)
        g.box(GOLD, s, 1.49, 0, .26, .14, .32)
    g.box(WOOD, 0, 2.26, 0, 2.64, .19, .22)
    g.post(HONEY, .24, 0, .044, .98, 1.25)
    g.post(OAK, .24, 0, .25, .41, 1, 8, .29)
    g.post(IRON, .24, 0, .31, .06, 1.34)
    return g


def archway():
    g = Part()
    for s in [-1, 1]:
        x = 1.51*s
        g.box(BASE, x, .31, 0, 1.34, .62, 1.54)
        g.post(LIME, x, 0, .51, 2.31, .55, 9, .37)
        for y in (.59, .85, 2.44, 2.66):
            g.post(BRONZE if y in (.85, 2.44) else EDGE, x, 0, .59, .13, y)
        g.box(STONE, x, 2.85, 0, 1.24, .41, 1.21)
        g.box(RED, x, 1.99, .57, .58, 1.75, .065)
        g.stud(GOLD, x, 1.67, .64, .19)
        g.box(GOLD, x, 1.21, .64, .6, .064, .051)
        candles(g, x, .54, .62)
    g.arch(EDGE, 0, 3, 0, 1.52, .67, 1.14, 13)
    g.arch(BRONZE, 0, 3, .59, 1.46, .11, .08, 13)
    g.box(BASE, 0, 4.46, .55, .85, .98, .27, pi/4)
    compass(g, 0, 4.46, .73, .48)
    return g


def brazier():
    g = Part()
    g.post(BASE, 0, 0, .97, .26, 0, 8)
    g.post(EDGE, 0, 0, .69, 1.11, .26, 8, .41)
    for y in (.42, 1.22):
        g.post(GOLD, 0, 0, .71, .114, y, 8)
    g.post(BRONZE, 0, 0, .5, .54, 1.29, 10, 1)
    g.post(INK, 0, 0, 1.08, .13, 1.79)
    for i in range(7):
        t = tau*i/7
        g.ring(LIGHT if i%3 else 'ff782f', [(1.9, .27, .27),
               (2.12, .21, .22, -.06, 0), (2.56+.24*cos(3*t), .016, .01, .18, .096)],
               5, cos(t)*.49, sin(t)*.49)
    g.post('fff0a3', 0, 0, .34, 1.12, 1.9, 6, .012)
    return g


def pier():
    g = Part()
    for x in (-1.32, 1.32):
        for z in (-.82, .82):
            g.post(WOOD, x, z, .17, 1.14, 0, 6)
            g.post(HONEY, x, z, .186, .088, .91, 6)
        g.box(WOOD, x, .29, 0, .32, .27, 2.26)
    for i in range(9):
        g.box((OAK, HONEY, WOOD)[i%3], i*.45-1.8, .52, .02*cos(i), .422, .17, 2.26)
    for x, h in [(-1.3, 3.5), (1.3, 2.87)]:
        g.post(OAK, x, -.47, .138, h, 0, 7)
        g.box(WOOD, x, h-.18, -.47, 1.41, .162, .21, -.04*x)
        g.post(GOLD, x, -.47, .17, .14, h-.49, 7)
        g.lantern(x*.61, h-1.18, -.47)
        g.post(DARK, x*.61, -.47, .036, .46, h-.6)
    g.barrel(-.75, .41, .59)
    return g


def sedge():
    g = Part()
    g.post('304e4a', 0, 0, 1.15, .11)
    for i in range(19):
        x, z = 1.22*sin(i*3.4), .68*cos(i*7)
        h = .79+.59*cos(2*i)
        g.box([FERN, LEAF, MOSS][i%3], x, h/2, z, .094, h, .111, -.34*sin(i))
        if i%3 == 0:
            g.post('8c9156', x, z, .037, h+.47, 0, 5)
            g.post(OAK, x, z, .092, .33, h+.28, 6)
    return g


def crane():
    g = Part()
    g.box(BASE, -.61, .21, 0, 2.36, .42, 1.78)
    for s in (-1, 1):
        g.box(OAK, -.7, 2.1, s*.39, .31, 4.16, .21)
        beam(g, WOOD, (-1.66, .29), (-.67, 2.16), s*.53, .2)
        beam(g, WOOD, (-.72, 1.36), (1.43, 3.91), s*.4, .19)
        beam(g, OAK, (-2.06, 3.14), (2.14, 4.14), s*.22, .31, .28)
        for x, y in [(-1.61, 3.21), (-.69, 3.45), (1.75, 4.02)]:
            g.box(IRON, x, y, s*.22, .22, .41, .36, .22)
    for y in (.71, 2.74, 3.9):
        g.box(HONEY, -.7, y, 0, .42, .14, 1.09)
    g.box(STONE, -1.77, 2.55, 0, .74, .95, .87)
    g.post(HONEY, 1.63, 0, .055, 2.12, 1.94)
    for s in [-1, 1]:
        beam(g, DARK, (1.63, 2.12), (1.63+s*.54, 1.27), 0, .082, .1)
    g.box(EDGE, 1.63, .99, 0, 1.28, .68, 1.11)
    for x in [1.22, 2.04]:
        g.box(IRON, x, .99, 0, .13, .73, 1.15)
    g.lantern(-.72, 1.57, .69)
    return g


def seam():
    g = Part()
    for i in range(8):
        x, z = sin(4*i)*1.13, cos(5*i)*.64
        g.ring([SLATE, STONE, BASE][i%3], [(0, .72, .61), (.5, .58, .61),
               (.75+.25*sin(i), .43, .38, .15, -.02)], 5, x, z)
        g.ring(CRYSTAL if i%3 else JADE, [(.48, .23, .21), (1.36+.45*sin(2*i), .15, .19, x*.28, z*.28),
               (1.61+.45*sin(2*i), .01, .03, x*.33, z*.33)], 5, x, z)
    return g


def oath():
    g = Part()
    g.box(BASE, 0, .17, 0, 4.02, .34, 1.97)
    g.box(STONE, 0, .43, 0, 3.79, .18, 1.75)
    for x in [-1.17, 0, 1.17]:
        h = 3.12-abs(x)*.8
        g.box('414656', x, h*.5+.52, 0, 1.04, h, .62)
        g.box(SLATE, x, h+.48, 0, .74, .74, .62, pi/4)
        g.box(INK, x, h*.5+.49, .33, .77, h-.25, .09)
        for s in [-1, 1]:
            g.box(BRONZE, x+s*.49, h*.5+.49, .34, .069, h, .11)
        g.stud(GOLD, x, h+.19, .405, .284)
        g.stud(CRYSTAL, x, h+.19, .457, .173)
        for i in range(4 if x else 8):
            g.box('ceb287', x-.06*cos(i), .98+.24*i, .414, .5+.17*sin(i), .051, .061)
        candles(g, x, .69, .52)
    return g


def lectern():
    g = Part()
    g.post(BASE, 0, 0, 1.17, .23, 0, 8)
    g.post(STONE, 0, 0, .36, 1.09, .22, 8, .58)
    g.box(BRONZE, 0, 1.39, 0, 1.81, .18, 1.21)
    for s in (-1, 1):
        g.box(RED, s*.39, 1.55, 0, .78, .08, .98, s*.18)
        g.box(WAX, s*.36, 1.62, 0, .72, .09, .87, s*.18)
        for i in range(4):
            g.box(INK, s*.36, 1.673, -.27+i*.18, .5, .013, .021, s*.18)
        candles(g, s*.72, .26, .23)
    return g


def dome():
    g = Part()
    g.post(OCHRE, 0, 0, 1.83, 2.54, 0, 8)
    for y in (.21, 2.52):
        g.post(LIME, 0, 0, 2.16, .24, y, 8)
    g.ring('31898e', [(2.64, 1.78, 1.78), (3.22, 1.71, 1.71),
                     (3.7, 1.24, 1.24), (4.19, .16, .16)], 12)
    g.post(GOLD, 0, 0, 1.78, .088, 3.21, 12, 1.68)
    g.post(GOLD, 0, 0, .18, .63, 4.13, 7, .026)
    for x in (-1.19, 0, 1.19):
        z = 1.81-.34*abs(x)
        g.box(INDIGO, x, 1.29, z, .79, 1.44, .11)
        g.arch(LIME, x, 1.75, z+.13, .43, .14, .25, 7)
        g.box(INK, x, 1.24, z+.01, .57, 1.11, .16)
        g.lantern(x, 1.03, z+.22)
    return g


def lodge():
    g = Part()
    gable(g, 3.96, 3.14, 2.22, 2.46, WOOD, SNOW)
    for y in [.22, .67, 1.11, 1.58, 1.93]:
        g.box(OAK, 0, y, 0, 4.17, .146, 3.38)
    for s in [-1, 1]:
        g.window(s*.91, 1.24, 1.71, .39)
        beam(g, OAK, (s*2.03, 2.14), (-s*.37, 5.03), 1.94, .22)
        for i in range(6):
            g.post('a7dcef', s*(1.65+.12*i), 1.79, .011,
                   .82+.21*sin(i), 2.01-.16*i, 5, .084)
    g.stud(LIGHT, 0, 3.04, 1.74, .41)
    g.box(STONE, -1.16, 3.16, -.54, .56, 2.35, .63)
    g.box(SNOW, -1.16, 4.28, -.54, .83, .21, .97)
    return g


def belfry():
    g = Part()
    g.box(BASE, 0, .86, 0, 3.22, 1.72, 2.82)
    g.box(EDGE, 0, 1.75, 0, 3.61, .24, 3.13)
    g.ring(GOLD, [(2.11, .71, .71), (2.29, .54, .54), (2.91, .42, .42),
                  (3.17, .2, .2)], 10)
    g.post(BRONZE, 0, 0, .14, 1.44, 1.98)
    for s in [-1, 1]:
        for t in [-1, 1]:
            g.box(STONE, 1.34*s, 2.64, 1.08*t, .35, 1.86, .46)
            g.post(GOLD, 1.54*s, 1.49*t, .17, .91, 3.69, 5, .02)
        g.box(RED, 1.34*s, 1.03, 1.64, .6, 1.44, .06)
        g.stud(GOLD, 1.34*s, .73, 1.71, .21)
    g.arch(EDGE, 0, 2.34, 1.17, 1.25, .25, .32, 9)
    g.box(STONE, 0, 3.62, 0, 3.66, .31, 3.22)
    g.post(SLATE, 0, 0, 2.4, 1.69, 3.74, 4, .42)
    g.post(GOLD, 0, 0, .18, .59, 5.36, 4, .02)
    return g


def orrery():
    g = Part()
    g.post(VOID, 0, 0, 2.14, .34, 0, 8)
    g.post(BRONZE, 0, 0, 1.69, .11, .34, 8)
    g.post(VOID, 0, 0, 1.62, .39, .44, 8, 1.17)
    for s in [-1, 1]:
        for t in [-1, 1]:
            g.ring('493864', [(0, .53, .53), (1.82, .32, .32, .34*s, 0),
                   (2.56, .03, .04, .29*s, 0)], 5, s*1.21, t*.91)
    g.hoop(GOLD, 0, 2.83, 1.91, 1.91, .154, 0, 360, 24)
    g.hoop(AMETHYST, 0, 2.83, 1.47, 1.47, .064, 0, 360, 24)
    g.ring(AMETHYST, [(1.61, .01, .01), (2.95, .68, .68), (4.14, .01, .01)], 6)
    for i in range(8):
        g.stud(LIME, 1.81*cos(i*pi/4), 2.83+1.81*sin(i*pi/4), .06, .22)
    return g


def backing(act):
    """Open frame on the rear third of a service pad. No roof above the NPC."""
    g = Part()
    base, trim, cloth = [(OCHRE, LIME, INDIGO), (WOOD, SNOW, '26626b'),
                         (BASE, EDGE, RED), (VOID, BRONZE, '703a86')][act-1]
    for s in [-1, 1]:
        x = 2.04*s
        g.post(base, x, 0, .192, 2.92, 0, 8)
        for y in (.16, 2.49, 2.89):
            g.post(trim, x, 0, .28, .16, y, 8)
        g.box(cloth, x, 1.66, .21, .51, 1.69, .052)
        g.stud(GOLD, x, 1.26, .27, .21)
        g.lantern(s*1.56, 1.89, 0)
        if act == 1:
            g.post(GOLD, x, 0, .21, .64, 3, 7, .021)
            beam(g, cloth, (x, 2.83), (0, 2.4), 0, .19, 1.22)
            g.arch(trim, x*.5, 2.36, .56, .84, .086, .09, 7)
        elif act == 2:
            beam(g, SNOW, (x*1.19, 2.61), (0, 3.59), 0, .24, 1.22)
            beam(g, OAK, (x*1.19, 2.49), (-s*.36, 3.62), .57, .17)
        elif act == 3:
            g.post(SLATE, x, 0, .42, .94, 3.08, 4, .022)
            beam(g, trim, (x, 2.27), (x*.53, 2.98), -.09, .16)
            g.box(cloth, x*.46, 2.81, .22, 1.25, .71, .11)
        else:
            g.ring(AMETHYST, [(3.15, .01, .01), (3.57, .27, .27),
                              (4.08, .01, .01)], 5, x, 0)
            beam(g, GOLD, (x, 2.86), (0, 3.63), 0, .09)
    g.box(base, 0, 2.71, -.14, 4.7, .29, .21)
    if act == 4:
        g.hoop(AMETHYST, 0, 3.03, .62, .62, .069)
    compass(g, 0, 2.84, .69, .43, AMETHYST if act==4 else LIGHT)
    return g


def verge(colors, organic=False):
    # Low tufts and small stones. Height stays under 40 cm, even in groups.
    g = Part()
    for i in range(9):
        x, z = cos(4*i)*.76, sin(6*i)*.51
        c = colors[i%3]
        if organic:
            g.ring(c, [(0, .093, .061), (.22+.151*cos(i), .008, .008, .165*sin(i), .06)], 3, x, z)
        else:
            g.ring(c, [(0, .18, .16), (.09+.07*cos(i), .12, .097, .04, .01)], 5, x, z)
    return g


def ridge(colors, capped=False):
    g = Part()
    for i in range(6):
        x = (i-2.5)*.71
        z = .12+.41*cos(i*2.1)
        y = .61+.42*sin(i*1.62)
        g.ring(colors[i%2], [(0, .74, .82), (y*.72, .62, .61),
               (y, .41, .44, .1, .08)], 5, x, z)
        if capped or i%2:
            g.ring(colors[2], [(y*.74, .64, .63), (y+.14, .44, .41, .17, .13)], 5, x, z)
    return g


def coping():
    g = Part()
    for i in range(4):
        x = (i-1.5)*1.13
        g.box(BASE, x, .24, 0, 1.11, .49, 1.26)
        g.box(STONE, x, .53, 0, 1.09, .18, 1.46)
    for x in [-1.69, .52]:
        g.box(STONE, x, .91, 0, .79, .73, 1.06)
        g.box(EDGE, x, 1.32, 0, .86, .17, 1.15)
    return g


def ground_detail(name):
    g = Part()
    if name == 'lilies':
        for x, z, r in [(-.4, .08, .45), (.45, .39, .3), (.12, -.39, .33)]:
            g.post(LEAF, x, z, r, .043, 0, 7)
            for i in range(5):
                t = i*tau/5
                g.post(WAX, x+.107*sin(t), z+.107*cos(t), .098, .136, .038, 4, .014)
            g.post(LIGHT, x, z, .072, .125, .04, 5)
    elif name == 'meadow':
        for i in range(8):
            x, z = sin(4*i)*.74, cos(5*i)*.57
            h = .16+.082*sin(2*i)
            g.post(LEAF, x, z, .028, h, 0, 4)
            g.post('eec671' if i%3 else 'd2b4ec', x, z, .041, .09, h, 5, .103)
    elif name == 'tablets':
        for i in range(3):
            x, z = (i-1)*.62, .23*cos(i*4)
            g.box(STONE, x, .055, z, .55, .11, .58)
            g.box(BRONZE, x, .115, z, .46, .019, .062)
            g.box(BRONZE, x, .115, z, .064, .019, .4)
    return g


PAIRS = [(waystone, stile), (niche, sarcophagus), (croft, well), (archway, brazier),
         (pier, sedge), (crane, seam), (oath, lectern)]
HUBS = [dome, lodge, belfry, orrery]


def library():
    for pair in PAIRS:
        for builder in pair:
            yield builder.__name__, builder()
    for i, builder in enumerate(HUBS, 1):
        yield builder.__name__, builder()
        yield 'court'+str(i), backing(i)
    yield 'rush', verge([MOSS, FERN, LEAF], True)
    yield 'straw', verge([HONEY, WAX, OCHRE], True)
    yield 'chips', verge([BASE, STONE, EDGE])
    yield 'rime', verge([SLATE, SNOW, '98bbc9'])
    yield 'shards', verge([VOID, '9068bc', '503e61'])
    yield 'mossbank', ridge(['435047', '646257', '687b3d'])
    yield 'badlands', ridge(['a35b39', '744333', 'ce8e4c'])
    yield 'snowbank', ridge([SLATE, '6294b0', SNOW], True)
    yield 'basalt', ridge([VOID, '493043', '65354a'])
    yield 'coping', coping()
    for name in ('lilies', 'meadow', 'tablets'):
        yield name, ground_detail(name)


def asset():
    # Authoring transforms arrange the library for inspection. The game only reads meshes.
    models = [(name, part, ((i%6)*6, 0, (i//6)*6), 0) for i, (name, part) in enumerate(library())]
    return pack('Landscapes', models)


if __name__ == '__main__':
    OUT.mkdir(exist_ok=True, parents=True)
    (OUT/'landscapes.glb').write_bytes(asset())
