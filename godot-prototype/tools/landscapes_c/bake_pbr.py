"""Bake Edran's periodic height fields into aligned RGB maps. No input images."""
from pathlib import Path
from io import BytesIO
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
OUT = ROOT / 'assets/edran_landscapes_c/pbr'
MATERIALS = ('loam', 'sand', 'frost', 'limestone', 'basalt', 'wood', 'gravel')
N = 1024
Y, X = np.mgrid[:N,:N].astype(np.float32) / N
TAU = np.float32(2*np.pi)


def smooth(v):
    t = np.clip(v, 0, 1)
    return t*t*(3-2*t)


def noise(rng, nx, ny=None):
    ny = ny or nx
    grid = rng.uniform(-1, 1, (ny, nx)).astype(np.float32)
    ix, iy = (X*nx).astype(int), (Y*ny).astype(int)
    u, v = smooth(X*nx-ix), smooth(Y*ny-iy)
    ax, ay = (ix+1)%nx, (iy+1)%ny
    return ((grid[iy,ix]*(1-u)+grid[iy,ax]*u)*(1-v)
            + (grid[ay,ix]*(1-u)+grid[ay,ax]*u)*v).astype(np.float32)


def cells(rng, count, warp):
    # Two closest periodic cell centres. Their difference follows the fissures.
    u, v = X*count+warp, Y*count+.73*warp
    grid = rng.uniform(.12,.88,(2,count,count)).astype(np.float32)
    ix, iy = np.floor(u).astype(int), np.floor(v).astype(int)
    best = np.full_like(X, 8)
    second = best.copy()
    for dy in (-1,0,1):
        for dx in (-1,0,1):
            i, j = ix+dx, iy+dy
            a,b = grid[:,j%count,i%count]
            d = ((a+i-u)**2+(b+j-v)**2).astype(np.float32)
            second = np.minimum(second,np.maximum(d,best))
            best = np.minimum(d,best)
    radius = np.sqrt(best)
    return radius, np.sqrt(second)-radius


def material(name):
    rng = np.random.default_rng(18074 + MATERIALS.index(name))
    cloud, patch, pits, grain, dust = [noise(rng,k) for k in (9,31,91,213,483)]
    grit = .48*pits + .32*grain + .20*dust
    if name in ('loam','gravel'):
        radius, gap = cells(rng, 43 if name=='loam' else 65, patch*.13+grain*.03)
        pebble = smooth((.48-radius)/.18)*smooth(gap/.14)
        pebble *= smooth((patch+.17 if name=='loam' else cloud+.64)*2.5)
        height = 4*cloud+5*patch+3*grit+pebble*(6 if name=='loam' else 8)
        stain, rough = .21*patch+.26*grit+.19*pebble, .90-.18*pebble
        pigment = (1.08,1.0,.86) if name=='loam' else (1.03,1,.94)
    elif name=='sand':
        wave = 29*Y+4*X+.44*cloud+.09*patch+.22*np.sin(TAU*(3*X+2*Y))
        ripple = np.sin(TAU*wave)+.25*np.sin(2*TAU*wave+.76)
        height = 4.1*ripple+cloud*6+2*grit
        stain, rough = .098*ripple+.13*cloud+.18*grit, .87+.06*patch
        pigment = (1.09,1,.85)
    elif name=='wood':
        # Across planks in X, along the grain in Y.
        stria = noise(rng,128,8)
        grain_line = np.sin(TAU*(78*X+.43*stria+.14*cloud+.17*np.sin(TAU*(6*X+3*Y))))
        split = smooth((noise(rng,177,12)-.49)*4)
        height = 2.1*grain_line+2.8*stria-6*split+1.1*grit
        stain, rough = .24*grain_line+.17*stria-.34*split, .60+.18*split+.10*stria
        pigment = (1.15,.98,.79)
    else:
        radius, gap = cells(rng, {'limestone':16,'basalt':11,'frost':8}[name],
                            cloud*.23+patch*.047+grain*.015)
        fracture = 1-smooth(gap/(.06 if name=='frost' else .125))
        if name=='frost':
            powder = smooth((cloud+.27*patch+.15)*2.5)
            height = 5*powder+1.7*patch+2.2*grit-4*fracture*(1-powder)
            stain, rough = .16*powder+.15*fracture+.08*grit, .28+.53*powder+.10*fracture
            pigment = (.91,1,1.09)
        elif name=='limestone':
            fossils = smooth((pits+.35*grain-.48)*5)
            height = 1.8*cloud+1.5*grit-3.5*fossils-3*fracture
            stain, rough = .13*cloud-.19*fossils-.12*fracture, .58+.24*fossils+.11*patch
            pigment = (1.04,1,.96)
        else:
            height = 7*cloud+3*patch+2.1*grit-13*fracture-4*radius
            stain, rough = -.35*fracture+.22*cloud+.20*grit, .64+.16*fracture+.15*patch
            pigment = (.97,.98,1.05)
    # Height is in artist units. Derivatives wrap in both directions. The
    # shader projects along increasing U and V (including the image Y axis).
    height += .62*dust
    dx,dy = [(np.roll(height,1,k)-np.roll(height,-1,k))*.128 for k in (1,0)]
    normal = np.stack((dx,dy,np.ones_like(dx)),axis=2)
    normal /= np.linalg.norm(normal,axis=2,keepdims=True)
    # Concavity at three radii in texels. No directional lighting in albedo.
    cavity = np.zeros_like(height)
    for radius in (2,7,18):
        neighbors = sum(np.roll(height,s*radius,k) for k in (0,1) for s in (-1,1))*.25
        cavity += np.maximum(0,neighbors-height)/(radius**.45)
    ao = np.maximum(.44,np.exp(-.076*cavity))
    orm = np.stack((ao,np.clip(rough+.10*grit+.038*dust,.18,.98),np.zeros_like(X)),axis=2)
    color = np.power(np.clip(.5*(1+stain+.06*dust)[...,None]*np.array(pigment),0,1),1/2.2)
    return {'albedo':color, 'normal':.5+.5*normal, 'orm':orm}


def encode(field):
    buf = BytesIO()
    Image.fromarray(np.rint(field*255).astype(np.uint8)).save(buf,format='PNG',compress_level=5)
    return buf.getvalue()


if __name__ == '__main__':
    OUT.mkdir(parents=True, exist_ok=True)
    for key in MATERIALS:
        for kind, data in material(key).items():
            (OUT/f'{key}_{kind}.png').write_bytes(encode(data))
