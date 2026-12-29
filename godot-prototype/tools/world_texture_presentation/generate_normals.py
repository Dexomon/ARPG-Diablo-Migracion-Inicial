"""OpenGL tangent normals from the same procedural fields as Edran's world art."""
from math import sqrt
from generate_textures import ROOT, ROWS, generate, png

SIZE = 512
OUT = ROOT / 'normals'
# Relief depth in metres per unit of the sampled height field.
DEPTH = {'ashlar': .093, 'paving': .094, 'shingle': .048, 'plank': .042,
         'leaf': .036, 'bark': .024, 'plaster': .065, 'basalt': .081,
         'sand': .075, 'snow': .065, 'forest': .058}


def bake(row):
    height = generate(row, height_size=SIZE)
    gain = DEPTH[row[1]] * SIZE / (8 * row[-1])
    # Wrap the Sobel stencil. V increases down the PNG, tangent +Y points up.
    lines = []
    for y, mid in enumerate(height):
        top, bottom = height[y-1], height[(y+1)%SIZE]
        line = bytearray()
        for x in range(SIZE):
            a,b = x-1,(x+1)%SIZE
            nx = (top[a]-top[b]+2*(mid[a]-mid[b])+bottom[a]-bottom[b])*gain
            ny = (bottom[a]-top[a]+2*(bottom[x]-top[x])+bottom[b]-top[b])*gain
            scale = 127.5/sqrt(1+nx*nx+ny*ny)
            line.extend((round(127.5+nx*scale),round(127.5+ny*scale),round(127.5+scale)))
        lines.append(line)
    return png(lines, SIZE)


if __name__=='__main__':
    OUT.mkdir(parents=True,exist_ok=True)
    for entry in ROWS:
        (OUT/(entry[0]+'.png')).write_bytes(bake(entry))
