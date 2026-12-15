"""Original models for Edran. Run with python3 -B tools/arsenal_c/generate.py."""
import math
from pathlib import Path
from mesh import Mesh

OUT = Path(__file__).resolve().parents[2] / "assets" / "edran_arsenal_c"
FAMILIES = ("mandoble", "martillo", "hacha", "maza", "daga", "garras",
            "nudillos", "arco", "baculo", "guadana", "varita")


def stem(g, low, high, r=.033):
    g.rod(0, (0, low), (0, high), r, r*1.13)
    for y in (low, -.105, .105, high-.06):
        g.rod(2, (0, y), (0, y+.038), r*1.42, r*1.24)
    g.rod(1, (0, low-.062), (0, low+.001), .009, r*1.4)
    if high > .5:
        g.rod(1, (0, .15), (0, high-.095), r*1.22, r*1.18)
        g.rod(3, (0, high-.13), (0, high-.112), r*1.3)


def wings(g, points, y, material=2, depth=.05, scale=1):
    for sign in (-1, 1):
        g.panel(material, [(sign*x*scale, y+v*scale) for x, v in points], depth, 1)


def sword(g, v, small):
    s = .56 if small else 1
    y = .135 if small else .19
    stem(g, -.15 if small else -.246, y)
    contours = [
        [(0, 0), (.115, .13), (.078, .27), (.069, .89), (0, 1.16)],
        [(0, 0), (.098, .12), (.055, .36), (.124, .76), (.091, 1.15),
         (.024, .84), (0, .63)],
        [(0, 0), (.134, .25), (.063, .22), (.105, .52), (.051, .47),
         (.08, .89), (0, 1.23)]
    ]
    wings(g, contours[v], y, 3, .024*s, s)
    wings(g, [(0, 0), (.05, .15), (.022, .38), (0, .61 if v == 1 else .98)],
          y, 1, .029*s, s)
    guards = [
        [(0, -.07), (.25, .005), (.307, .132), (.16, .074), (0, .09)],
        [(0, -.08), (.25, -.151), (.18, .018), (0, .11)],
        [(0, -.065), (.17, .029), (.26, .31), (.091, .11), (0, .16)]
    ]
    wings(g, guards[v], y, scale=s)
    g.jewel(0, y+.035*s, .067*s)
    g.jewel(0, y+.233*s, .028*s, .032*s, 2.6)


def heavy(g, v, family):
    y = .83 if family == "martillo" else .705
    stem(g, -.31, y+.16, .038)
    if family == "hacha":
        crescent = [(0, -.05), (.14, -.1), (.235, -.31), (.35, -.11),
                    (.36, .066), (.286, .25), (.148, .09), (0, .065)]
        for sign in ([1, -1] if v == 0 else [1]):
            shape = crescent if v != 2 else [
                (0, -.056), (.23, -.135), (.224, -.39), (.42, -.083),
                (.33, -.078), (.422, .26), (.18, .13), (0, .066)]
            for mat, scale, depth in [(3, 1, .033), (1, .83, .045)]:
                g.panel(mat, [(sign*x*scale, y+h*scale) for x, h in shape], depth, 2)
        if v == 1:
            g.panel(2, [(0, y-.06), (-.162, y-.04), (-.27, y+.215), (0, y+.09)])
        if v == 2:
            g.hoop(2, -.096, y, .131, .131, .039, 40, 302)
    elif family == "martillo":
        outlines = [
            [(0, -.132), (.274, -.16), (.348, -.119), (.348, .119),
             (.274, .16), (0, .132)],
            [(0, -.11), (.351, -.205), (.285, 0), (.351, .205), (0, .11)],
            [(0, -.14), (.178, -.095), (.285, -.225), (.32, -.115),
             (.32, .115), (.285, .225), (.178, .095), (0, .14)]
        ]
        wings(g, outlines[v], y, 2, .115)
        wings(g, [(0, -.08), (.218, -.096), (.272, 0), (.218, .096), (0, .08)], y, 0, .12)
        wings(g, [(.105, 0), (.2, -.053), (.225, 0), (.2, .053)], y, 4, .124)
        g.rod(2, (0, y-.19), (0, y+.19), .1)
    else:
        for i in range(6+v):
            a = math.tau*i/(6+v)
            x, h = math.sin(a), math.cos(a)
            length = .275 if v == 1 or (v == 2 and i%2 == 0) else .215
            g.rod(3, (.102*x, y+.102*h), (length*x, y+length*h),
                  .064, .008 if v else .046, 5)
        g.hoop(2, 0, y, .158, .158, .069)
        if v == 2:
            g.hoop(1, 0, y, .209, .209, .022)
    g.jewel(0, y, .087, .135 if family == "martillo" else .082)


def fists(g, v, claws):
    g.rod(0, (0, -.127), (0, .086), .112, .151)
    for y in (-.111, -.063, .055):
        g.rod(2, (0, y), (0, y+.025), .151, .162)
    if claws:
        count = (3, 2, 4)[v]
        for i in range(count):
            pos = i-(count-1)/2
            x = pos*.079
            offset = .049*pos
            top = (.435, .39, .335)[v]-.059*abs(pos)
            g.panel(3, [(x-.034, .082), (x+offset-.027, top-.08),
                        (x+offset+.015*(1-v), top), (x+.036, .082)], .053, 1)
    else:
        for i in range(-1, 2):
            g.jewel(i*.096, .094, .052, .081, (1, 1.72, 1.3)[v], 3)
        if v == 0:
            g.hoop(2, 0, .024, .206, .182, .036)
        elif v == 1:
            wings(g, [(.11, -.104), (.205, .219), (.125, .101)], 0)
        else:
            g.hoop(2, 0, .04, .22, .214, .042, 132, 408)
            g.jewel(0, .21, .052, .06)
    g.jewel(0, .001, .071, .149, 1)


def bow(g, v):
    stem(g, -.135, .135)
    arcs = [
        [(0, .11), (.152, .34), (.126, .554), (-.146, .803)],
        [(0, .11), (.206, .276), (.09, .474), (-.151, .671), (-.104, .852)],
        [(0, .11), (.073, .324), (.213, .443), (-.013, .566), (-.14, .836)]
    ]
    for sign in (-1, 1):
        points = [(x, h*sign) for x, h in arcs[v]]
        for i, (a, b) in enumerate(zip(points, points[1:])):
            g.rod(1 if i%2 else 2, a, b, .05-i*.008, .041-i*.008)
        x, y = points[1]
        g.jewel(x, y, .056)
        g.panel(3, [(x-.055, y), (x+.165-.03*v, y+sign*(.06+.099*v)),
                    (x+.03, y-.072*sign)], .024, 2)
        g.rod(4, points[-1], (points[-1][0], 0), .006, count=5)


def arcane(g, v, wand):
    size = .64 if wand else 1
    y = .474 if wand else .951
    stem(g, -.16 if wand else -.545, y-.14*size)
    if v == 0:
        g.hoop(2, 0, y, .197*size, .197*size, .033*size)
        for i in range(8):
            t = i*math.tau/8
            g.rod(3, (.17*size*math.sin(t), y+.17*size*math.cos(t)),
                  (.265*size*math.sin(t), y+.265*size*math.cos(t)), .03*size, .003, 5)
    elif v == 1:
        wings(g, [(0, -.19), (.168, -.059), (.135, .272), (.044, .123),
                  (.101, .126), (.099, -.014), (0, -.096)], y, 2, .041, size)
        g.jewel(0, y+.202*size, .034*size)
    else:
        g.hoop(2, 0, y+.04*size, .193*size, .215*size, .052*size, 110, 383)
        g.hoop(1, 0, y+.03*size, .253*size, .29*size, .022*size, 216, 434)
    g.jewel(0, y, .095*size, .036*size, 1.25 if v != 1 else 1.52)


def reaper(g, v):
    y = .966
    stem(g, -.57, y+.12)
    outline = [(0, .074), (.245, .059), (.526, -.042), (.697, -.212),
               (.78, -.5), (.577, -.26), (.314, -.142), (0, -.065)]
    for sign in ([-1, 1] if v == 1 else [1]):
        for scale, mat, depth in [(1, 3, .021), (.83, 1, .026)]:
            g.panel(mat, [(sign*x*scale*(.69 if v == 1 else 1), y+dy*scale)
                          for x, dy in outline], depth, 2)
    if v == 2:
        g.panel(2, [(x*.6, y-.139+h*.77) for x, h in outline], .019)
        g.hoop(2, -.09, y, .144, .144, .039)
    elif not v:
        g.panel(2, [(0, y+.04), (-.29, y+.187), (-.14, y-.054), (0, y-.054)])
    g.jewel(0, y, .074)


def model(family, v):
    g = Mesh()
    if family in ("mandoble", "daga"):
        sword(g, v, family == "daga")
    elif family in ("hacha", "martillo", "maza"):
        heavy(g, v, family)
    elif family in ("garras", "nudillos"):
        fists(g, v, family == "garras")
    elif family == "arco":
        bow(g, v)
    elif family == "guadana":
        reaper(g, v)
    elif family in ("baculo", "varita"):
        arcane(g, v, family == "varita")
    else:
        raise ValueError(family)
    return g.encode(f"{family}_{v}", v)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for key in FAMILIES:
        for variant in range(3):
            (OUT / f"{key}_{variant}.glb").write_bytes(model(key, variant))
