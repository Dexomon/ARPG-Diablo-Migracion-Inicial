"""Class mantles. Each panel follows the torso as a rigid ornament."""
from generate import OUT, Mesh, wings

CLASSES = ("guerrero", "paladin", "cazador", "asesino", "monje", "arcanista", "nigromante")


def crest(cls):
    g = Mesh()
    style = (0, 0, 1, 2, 0, 1, 2)[CLASSES.index(cls)]
    length = (.23, .28, .31, .18, .22, .26, .35)[CLASSES.index(cls)]
    wings(g, [(0, .099), (.183, .109), (.148, -.061), (0, -length)], 0, 0, .017)
    wings(g, [(0, -.12), (.165, .08), (.121, -.095), (0, -length)], 0, 2, .019)
    wings(g, [(0, -.086), (.148, .065), (.106, -.09), (0, -length+.043)], 0, 1, .022)
    if cls == "guerrero":
        wings(g, [(0, .021), (.208, .114), (.17, .036), (0, -.081)], 0, 2, .028)
    elif cls == "paladin":
        g.hoop(3, 0, 0, .108, .108, .028)
        g.rod(2, (0, -.21), (0, .104), .012, .04, 4)
    elif cls == "cazador":
        for i in range(3):
            wings(g, [(0, 0), (.189-i*.029, .094), (.11-i*.02, .012), (0, -.039)],
                  .01-.06*i, 3, .029)
    elif cls == "asesino":
        wings(g, [(.021, .02), (.195, .094), (.062, -.116)], 0, 3, .037)
    elif cls == "monje":
        g.hoop(2, 0, .004, .11, .099, .037)
        g.jewel(0, -.147, .031, .03)
    elif cls == "arcanista":
        g.hoop(3, 0, .005, .123, .106, .038, 154, 386)
        g.jewel(0, -.17, .036, .025)
    else:
        wings(g, [(.008, -.007), (.156, .146), (.106, -.053), (.03, -.131)], 0, 3, .027)
        g.rod(3, (0, -.278), (0, -.04), .005, .042, 4)
    g.jewel(0, .008, .053, .048)
    return g.encode("insignia_"+cls, style)


if __name__ == "__main__":
    for name in CLASSES:
        (OUT / "insignias" / f"{name}.glb").write_bytes(crest(name))


def regalia(cls, kind):
    """Filigree attached to a rigid head or either upper arm."""
    g = Mesh()
    style = [0, 0, 1, 2, 0, 1, 2][CLASSES.index(cls)]
    if kind == "hombro":
        width = .23 if cls == "paladin" else .18
        g.rod(0, (0, -.038), (0, .067), width, width*.85)
        g.rod(2, (0, -.055), (0, -.034), width*1.08, width)
        g.rod(1, (0, .066), (0, .124), width*.86, width*.42)
        g.rod(3, (0, .122), (0, .138), width*.44, width*.31)
        g.jewel(0, .017, .039, width*.94)
        if cls in ("nigromante", "asesino", "paladin"):
            for sign in (-1, 1):
                g.rod(2, (.06*sign, .061), (.135*sign, .201 if cls == "nigromante" else .152),
                      .048, .006, 5)
    else:
        hood = cls in ("cazador", "nigromante", "asesino")
        width = .237 if hood else .209
        g.rod(2, (0, -.025), (0, .003), width, width*.995, 12)
        g.rod(0, (0, 0), (0, .046), width, width*.98, 12)
        g.rod(2, (0, .046), (0, .056), width*.987, width*.99, 12)
        g.jewel(0, .022, .037, width*1.03)
        if cls == "paladin":
            wings(g, [(.155, .013), (.23, -.015), (.31, .219), (.189, .118)], 0, 3, .039)
            wings(g, [(.16, .03), (.214, .024), (.258, .141)], 0, 2, .044)
        elif cls == "nigromante":
            wings(g, [(.13, .01), (.197, 0), (.317, .176), (.266, .338),
                      (.239, .189)], 0, 3, .05)
        elif cls == "arcanista":
            g.hoop(2, 0, .158, .182, .176, .032, 5, 175)
            g.jewel(0, .331, .043, .016)
        elif cls == "asesino":
            wings(g, [(.162, .03), (.26, -.034), (.312, .198)], 0, 1)
        elif cls == "cazador":
            g.panel(2, [(.135, .015), (.224, .043), (.327, .28), (.216, .217)], .018)
            g.panel(1, [(.18, .028), (.239, .074), (.322, .231)], .024)
        elif cls == "monje":
            g.rod(0, (0, .071), (0, .191), .081, .059)
            g.rod(2, (0, .102), (0, .129), .087, .077)
    return g.encode(kind+"_"+cls, style)


if __name__ == "__main__":
    for name in CLASSES[1:]:
        for part in ("diadema", "hombro"):
            (OUT / "insignias" / f"{part}_{name}.glb").write_bytes(regalia(name, part))
