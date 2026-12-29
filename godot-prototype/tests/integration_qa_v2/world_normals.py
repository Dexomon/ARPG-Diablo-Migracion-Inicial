"""Validate all world normal tiles independently of the renderer."""
from pathlib import Path
import sys

root = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(root / "tools/world_texture_presentation"))
from generate_normals import ROWS, SIZE, OUT, bake
from verify_textures import decode


def check_tiles(rebuild):
    assert {p.stem for p in OUT.glob('*.png')} == {r[0] for r in ROWS}
    unique = set()
    for row in ROWS:
        data = (OUT/(row[0]+'.png')).read_bytes()
        if rebuild:
            assert data == bake(row), row[0]
        unique.add(data)
        pixels = b''.join(decode(data, SIZE))
        red, green, blue = (pixels[j::3] for j in range(3))
        assert min(blue) >= 128
        for channel in (red, green):
            assert min(channel) < 126 and max(channel) > 129, row[0]
        # At most sqrt(3)/255 of vector error after RGB8 quantization.
        squares = [(2*c-255)**2 for c in range(256)]
        assert all(253**2 < squares[x]+squares[y]+squares[z] < 257**2
                   for x,y,z in zip(red,green,blue)), row[0]
    assert len(unique) == len(ROWS) == 15
    print(f'{len(ROWS)} tiles, {len(ROWS)*SIZE**2} unit normals. Rebuilt: {rebuild}')


if __name__ == '__main__':
    check_tiles('--rebuild' in sys.argv)
