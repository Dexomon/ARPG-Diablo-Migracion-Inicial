"""Original low-poly ground cover for Edran. Metres, Y up, one surface per species."""
from math import cos, sin, tau
from landmarks import OUT, Part, pack, tint


def rosette(dark, light, count, radius, height, width, blossom=None):
    g = Part()
    for i in range(count):
        # Two folded faces catch the light differently along the central rib.
        angle = i * 2.39996
        x, z = cos(angle), sin(angle)
        r = radius * (1 - .62 * i / count)
        h = height * (.36 + .51 * i / count + .13 * sin(4 * i))
        root = (.06*x, -.025, .06*z)
        tip = (r*x, h, r*z)
        ridge = (r*x*.45, h*.83, r*z*.45)
        for sign, color in ((-1, dark), (1, light)):
            edge = (x*r*.5 + sign*z*width, h*.47, z*r*.5 - sign*x*width)
            for paint, a, b, c in [(dark, root, edge, ridge), (color, ridge, edge, tip)]:
                if (b[2]-a[2])*(c[0]-a[0]) < (b[0]-a[0])*(c[2]-a[2]):
                    b, c = c, b
                g.tri(paint, a, b, c)
    if blossom:
        g.post(dark, 0, 0, .018, height, 0, 3, .012)
        for i in range(5):
            a = -tau*i/5
            g.tri(blossom, (0,height-.04,0),
                  (.126*cos(a+.48),height,.126*sin(a+.48)),
                  (.126*cos(a-.48),height,.126*sin(a-.48)))
        g.post('efae50', 0, 0, .044, .047, height-.033, 4, .025)
    return g


def outcrop(base, cap, height, width, lean):
    g = Part()
    for i, (x,z,k) in enumerate([(0,0,1),(-.21,.08,.59),(.14,-.16,.7),(.08,.22,.38)]):
        w, h = width*k, height*k
        dx, dz = x*lean, z*lean
        # Broken prisms with a band of exposed stone or glacial facets.
        ring = [(x+dx+w*cos(j*tau/5),h*(.65+.09*sin(j*3+i)),z+dz+w*.8*sin(j*tau/5))
                for j in range(5)]
        for j, tip in enumerate(ring):
            edge = ring[j-1]
            def foot(p):
                return (x+(p[0]-dx-x)*1.18,-.035,z+(p[2]-dz-z)*1.18)
            g.quad(tint(base,.78+.06*j),foot(tip),foot(edge),edge,tip)
            g.tri(tint(cap,.75+.06*((j+i)%5)),tip,edge,(x+dx*1.14,h,z+dz*1.14))
    return g


def asset():
    library = {
        'fern':rosette('244738','73964a',11,.40,.38,.064),
        'aster':rosette('39512d','93a947',7,.31,.43,.043,'fce4bd'),
        'sedge':rosette('274c49','99b452',11,.27,.53,.028),
        'agave':rosette('604735','cf9149',9,.36,.44,.063,'ed7442'),
        'lichen':outcrop('575750','89a15d',.18,.195,.08),
        'scree':outcrop('534c51','ac9477',.154,.186,.06),
        'quartz':outcrop('487698','c6f4fe',.39,.117,.45),
        'scoria':outcrop('392835','d55b26',.21,.15,.32),
        'violet':outcrop('49345d','b57eeb',.41,.105,.55),
    }
    return pack('Understory', [(name, part, (i%3,0,i//3), 0)
                               for i,(name,part) in enumerate(library.items())])


if __name__ == '__main__':
    (OUT/'understory.glb').write_bytes(asset())
