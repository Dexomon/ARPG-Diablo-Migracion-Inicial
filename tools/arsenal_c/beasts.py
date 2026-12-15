"""Rigid ornaments for the original creature rigs. Two surfaces per model."""
from generate import Mesh, OUT, wings

KINDS = ("goblin", "skeleton", "golem", "spider", "dragon", "void", "leader", "guardian")


def beast(kind):
    g = Mesh()
    style = (0, 2, 1, 2, 0, 2, 0, 2)[KINDS.index(kind)]
    if kind == "spider":
        wings(g, [(0, -.08), (.184, -.03), (.362, .182), (.163, .096), (0, .034)], 0, 2)
        wings(g, [(.074, .001), (.208, .27), (.1, .19)], 0, 2)
        g.jewel(0, .085, .074, .052)
    elif kind in ("guardian", "leader"):
        g.hoop(2, 0, .012, .24, .24, .034, 15, 165, 10)
        for x in (-2, -1, 0, 1, 2):
            g.jewel(x*.099, .245-.024*x*x, .042, .024, 2.3 if x == 0 else 1.5)
        if kind == "guardian":
            wings(g, [(.21, .059), (.38, .364), (.36, .105), (.24, -.013)], 0, 2)
    else:
        radius = (.195 if kind in ("dragon", "golem") else .222 if kind == "void" else .162)
        g.rod(2, (0, -.034), (0, .054), radius, radius*1.06)
        g.jewel(0, .019, .045, radius*1.085)
        if kind == "goblin":
            g.panel(2, [(-.156, .01), (-.283, .204), (-.11, .136), (-.055, .021)])
            g.jewel(-.191, .113, .026, .044)
        if kind in ("dragon", "skeleton"):
            wings(g, [(.087, 0), (.193, -.016), (.303, .194), (.172, .123)], 0, 2,
                  scale=1.34 if kind == "dragon" else .86)
        if kind == "golem":
            for i in (-1, 0, 1):
                g.rod(2, (i*.098, .008), (i*.153, .19-.048*abs(i)), .078, .009, 5)
        if kind == "void":
            wings(g, [(.128, .031), (.229, -.066), (.272, .241), (.208, .133)], 0, 2)
            g.jewel(0, .147, .057, .179)
    g.faces[2].extend(g.faces.pop(0, []))
    g.faces[2].extend(g.faces.pop(1, []))
    return g.encode("beast_"+kind, style)


if __name__ == "__main__":
    (OUT / "criaturas").mkdir(exist_ok=True)
    for name in KINDS:
        (OUT / "criaturas" / f"{name}.glb").write_bytes(beast(name))
