"""C-AP7. Occupational garments for the female civilian rig, in metres."""
from pathlib import Path
import importlib.util

root = Path(__file__).resolve().parents[2]
spec = importlib.util.spec_from_file_location("forms", root/"tools/lineages_c/heroines.py")
forms = importlib.util.module_from_spec(spec)
spec.loader.exec_module(forms)
kit = forms.kit
OUT = root/"assets/edran_towns_c/civilian_attire.glb"


def jacket(index):
    piece = kit.top(index)
    if index == 0:
        # Embroidered linen closure with a pair of brass pins.
        for side in (-1, 1):
            piece.box(kit.LINEN,side*.047,.276,.157,.012,.221,.01,side*.17)
            piece.box(kit.GOLD,side*.063,.39,.165,.029,.029,.015,.785)
    elif index == 1:
        # Apron with stitched pocket and two small loops for tools.
        for side in (-1, 1):
            piece.box(kit.SEAM,side*.101,.244,.208,.009,.094,.008)
            piece.box(kit.GOLD,side*.101,.287,.214,.017,.017,.011,.785)
    elif index in (3,4):
        for side in (-1,1):
            piece.box(kit.LINEN,side*.081,.319,.161,.012,.15,.016,-side*.49)
    return forms.tailor(piece)


def parts():
    for i in range(7):
        yield 'civilTop'+str(i), jacket(i)
    for i in range(4):
        yield 'civilArm'+str(i), forms.tailor(kit.arm(i),forms.shoulder)
    # Preserve the split work apron and steel tassets, absent from the player bank.
    for i in (2,3):
        yield 'civilLower'+str(i), kit.lower(i)
    for i in (6,9):
        yield 'civilDetail'+str(i), forms.tailor(kit.accessory(i))


def build():
    previous = kit.parts
    try:
        kit.parts = parts
        return kit.build()
    finally:
        kit.parts = previous


if __name__ == '__main__':
    OUT.write_bytes(build())
    print(OUT.name, len(list(parts())), OUT.stat().st_size)
