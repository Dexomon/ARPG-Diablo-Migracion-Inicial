"""Tileable height, mineral and botanical masks. No source photographs or plugins."""
from math import sin, cos, tau, floor, ceil, exp
from random import Random
import struct
import zlib

from ground import chunk, SIDE, OUT


def lattice(rng, n):
    table = [[rng.uniform(-1, 1) for _ in range(n)] for _ in range(n)]
    coords = []
    for i in range(SIDE):
        x = i * n / SIDE
        k = floor(x)
        t = x-k
        coords.append((k, (k+1)%n, t*t*(3-2*t)))
    for a, b, v in coords:
        row = [x+(y-x)*v for x, y in zip(table[a], table[b])]
        yield from (row[i]+(row[j]-row[i])*u for i, j, u in coords)


def idx(x, y):
    return y % SIDE * SIDE + x % SIDE


def clamp(f):
    return max(0, min(255, round(f)))


def minerals(rng):
    # Warped, chipped shale flakes in loose clusters. The relief's central
    # differences wrap at both boundaries, so the highlights have no seam.
    h = [5*a+3*b+1.7*c+1.2*d for a,b,c,d in zip(*(lattice(rng,n) for n in (13,32,67,151)))]
    mask = [0.] * len(h)
    for _ in range(92):
        a, b = rng.randrange(SIDE), rng.randrange(SIDE)
        direction = rng.random()*tau
        for _ in range(rng.randint(6,23)):
            x, y = round(rng.gauss(a,18)), round(rng.gauss(b,14))
            theta = rng.gauss(direction,.7)
            ca, sa = cos(theta), sin(theta)
            r = 1.7+10*rng.random()**3
            aspect = rng.uniform(1.1,2.4)
            tone = rng.uniform(.45,1)
            for j in range(-ceil(r),ceil(r)+1):
                for i in range(-ceil(r),ceil(r)+1):
                    u, v = (ca*i+sa*j)/r, (ca*j-sa*i)*aspect/r
                    # Broken facets, not perfect disks.
                    t = 1-max(abs(u),abs(v),abs(u+.81*v)*.76,abs(v-.62*u)*.9)
                    if t <= 0:
                        continue
                    k = idx(x+i,y+j)
                    relief = min(1,t*2.9)*(1-.16*u-.13*v)
                    mask[k] = max(mask[k],relief*tone)
    h = [a+10*b for a,b in zip(h,mask)]
    for y in range(SIDE):
        for x in range(SIDE):
            yield (clamp(128+13*(h[idx(x-1,y)]-h[idx(x+1,y)])),
                   clamp(128+13*(h[idx(x,y-1)]-h[idx(x,y+1)])),clamp(238*mask[idx(x,y)]))


def stroke(field,x,y,dx,dy,width,tone):
    n = ceil((abs(dx)+abs(dy))*1.5)
    for j in range(n):
        u = j/n
        w = width*(1-u)
        i, k = round(x+dx*u),round(y+dy*u)
        for b in range(-floor(w),floor(w)+1):
            for a in range(-floor(w),floor(w)+1):
                key = idx(i+a,k+b)
                field[key] = max(field[key],clamp(tone*(.55+.45*u)))


def meadow(rng):
    blades = bytearray(SIDE*SIDE)
    for _ in range(125):
        x, y = rng.randrange(SIDE),rng.randrange(SIDE)
        for _ in range(24):
            u, v = rng.gauss(x,17),rng.gauss(y,14)
            for _ in range(4):
                t, r = rng.uniform(-1.2,1.9),rng.uniform(3,11)
                stroke(blades,u,v,r*sin(t),-r*cos(t),1.58,rng.randrange(88,256))
    return blades


def blooms(rng):
    # Branching needles in the cold, pale salt rosettes in dry districts.
    out = bytearray(SIDE*SIDE)
    for _ in range(96):
        x,y,theta = rng.randrange(SIDE),rng.randrange(SIDE),rng.random()*tau
        for _ in range(rng.randint(3,8)):
            t = theta+rng.uniform(-1.65,1.65)
            r = rng.uniform(5,32)
            dx,dy = r*cos(t),r*sin(t)
            stroke(out,x,y,dx,dy,2,255)
            for sign in (-1,1):
                for i in range(2,7):
                    u = i*.1
                    length = (.55-u*.64)*r
                    stroke(out,x+dx*u,y+dy*u,length*cos(t+sign*.7),length*sin(t+sign*.7),1,193)
    return out


def wood(rng):
    # Grain ridges flow around knots. Horizontal coordinate spans 16 boards.
    noise = list(lattice(rng,37))
    knots = [(rng.uniform(.21,.79),rng.random()) for _ in range(16)]
    data = bytearray()
    for j in range(SIDE):
        y = j/SIDE
        for i in range(SIDE):
            x = i*16/SIDE
            a,b = knots[floor(x)]
            u,v = x%1-a,((y-b+.5)%1-.5)*6
            d = (u*u+v*v)**.5
            bark = x+.21*u/(d+.1)*exp(-d*d*6)+.026*sin(tau*(y*2+x*.25))+.022*noise[idx(i,j)]
            wave = 6*tau*bark
            data.append(clamp(127+38*sin(wave)+26*sin(2*wave)+17*cos(wave*1.5)
                              +35*noise[idx(i,j)]-86*exp(-d*d*94)))
    return data


def encode(rows):
    field = bytes(channel for pixel in rows for channel in pixel)
    assert len(field)==3*SIDE*SIDE
    pixels = b''.join(b'\0'+field[i:i+3*SIDE] for i in range(0,len(field),3*SIDE))
    return (b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',SIDE,SIDE,8,2,0,0,0))+
            chunk(b'IDAT',zlib.compress(pixels,9))+chunk(b'IEND',b''))


def build():
    rng = Random(0x84C)
    return {"relief":encode(minerals(rng)), "patina":encode(zip(meadow(rng),blooms(rng),wood(rng)))}


if __name__ == '__main__':
    for key, raw in build().items():
        OUT.with_name(key+'.png').write_bytes(raw)
