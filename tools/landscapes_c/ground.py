"""Bake seamless data channels for the regional terrain shader using the standard library."""
from math import cos, sin, tau, floor, ceil
from pathlib import Path
from random import Random
import struct
import zlib

OUT = Path(__file__).resolve().parents[2]/'assets/edran_landscapes_c/strata.png'
SIDE = 512


def leaves(rng):
    # Elliptical serrated leaf silhouettes gathered around windfall patches.
    field = bytearray(SIDE*SIDE)
    for _ in range(56):
        u,v = rng.randrange(SIDE),rng.randrange(SIDE)
        direction = rng.random()*tau
        for _ in range(rng.randrange(4,17)):
            x,y = u+round(rng.gauss(0,17)),v+round(rng.gauss(0,17))
            length = rng.uniform(2.6,6.6)
            theta = direction+rng.uniform(-1.3,1.3)
            ca,sa = cos(theta),sin(theta)
            radius = ceil(length)
            value = rng.randrange(135,255)
            for j in range(-radius, radius+1):
                for i in range(-radius, radius+1):
                    along = (i*ca+j*sa)/length
                    across = (j*ca-i*sa)/length
                    width = .39*(1-along*along)*(1+.18*cos(12*along))
                    if abs(across) < width:
                        k = ((y+j)%SIDE)*SIDE + (x+i)%SIDE
                        field[k] = round(value*(.69 if abs(across)<.063 else 1))
    return field


def cracks(rng):
    # Distance to the nearest Voronoi boundary, with periodic coordinate warping.
    n = 9
    cells = [[(.15+.70*rng.random(),.15+.70*rng.random()) for _ in range(n)] for _ in range(n)]
    out = bytearray()
    for j in range(SIDE):
        v = j/SIDE
        for i in range(SIDE):
            u = i/SIDE
            x = n*u+.109*sin(5*tau*v)+.036*sin(tau*(14*v+9*u))
            y = n*v+.131*cos(4*tau*u)+.034*sin(tau*(11*v-17*u))
            a,b = floor(x),floor(y)
            d0 = d1 = 10
            for k in range(b-1,b+2):
                for h in range(a-1,a+2):
                    dx,dy = cells[k%n][h%n]
                    d = (h+dx-x)**2+(k+dy-y)**2
                    if d < d0:
                        d0,d1 = d,d0
                    elif d < d1:
                        d1 = d
            dist = (d1**.5-d0**.5)*SIDE/n
            out.append(round(255/(1+dist*dist*.87)))
    return out


def ripples():
    out = bytearray()
    for j in range(SIDE):
        v = j*tau/SIDE
        for i in range(SIDE):
            u = i*tau/SIDE
            wave = 18*v+3*u+2.7*sin(2*u+v)+.74*cos(6*u-2*v)+1.21*sin(4*v-u)
            out.append(round(125+83*sin(wave)+27*sin(2*wave+.6)+16*cos(3*u+v)))
    return out


def chunk(kind, payload):
    return struct.pack('>I',len(payload))+kind+payload+struct.pack('>I',zlib.crc32(kind+payload))


def build():
    rng = Random(0x83C)
    field = bytearray(SIDE*SIDE*3)
    field[0::3],field[1::3],field[2::3] = leaves(rng),cracks(rng),ripples()
    pixels = b''.join(b'\0'+field[i:i+3*SIDE] for i in range(0,len(field),3*SIDE))
    return (b'\x89PNG\r\n\x1a\n'+chunk(b'IHDR',struct.pack('>IIBBBBB',SIDE,SIDE,8,2,0,0,0))+
            chunk(b'IDAT',zlib.compress(pixels,9))+chunk(b'IEND',b''))


if __name__ == '__main__':
    OUT.write_bytes(build())
