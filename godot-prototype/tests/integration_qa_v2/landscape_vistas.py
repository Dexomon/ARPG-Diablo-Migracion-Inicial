"""Offline bounds and contract regression for animated regional scenery."""
from pathlib import Path
import math
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT/'tools/landscapes_c'))
from landscapes import geometry, literal
from vistas import build, REGIONS
import ground


def source(key):
    return literal('scripts/landscapes_c/vistas.gd',key)


def sweep(name, points):
    # The placement pushes the shelf towards its road but leaves 2.65 m.
    # For a complete revolution the bounds are analytic. For the optical
    # arm use extrema over the entire arc, including both endpoints.
    if not name.endswith('_moving'):
        assert all(abs(x)<2.65 and abs(z)<2.65 for x,_,z in points), name
        return
    mode,ox,oy,rate,amplitude = source('MOTION')[name[:-7]]
    assert rate != 0 and mode in (1,2,3)
    for x,y,z in points:
        assert abs(z)<2.65
        r = math.hypot(x-ox,y-oy)
        if mode == 1:
            assert abs(ox)+r < 2.65 and oy-r >= 0, name
        elif mode == 2:
            alpha = math.atan2(y-oy,x-ox)
            lo,hi = alpha-amplitude,alpha+amplitude
            angles = [lo,hi]+[n*math.pi/2 for n in range(-4,5) if lo<=n*math.pi/2<=hi]
            for theta in angles:
                assert abs(ox+r*math.cos(theta)) < 2.65 and oy+r*math.sin(theta)>=0, name
        else:
            assert abs(x)<2.65 and y-amplitude>=0, name


if __name__ == '__main__':
    models, motion = source('MODELS'),source('MOTION')
    world = literal('scripts/world_v2/world_data.gd','DATA')
    districts = literal('scripts/landscapes_c/profiles.gd','DISTRICTS')
    finishes = literal('scripts/landscapes_c/profiles.gd','FINISH')
    assert len({tuple(finishes[districts[k][4]]) for k in world['regions']}) == 35
    assert set(models) == {key for key,row in world['regions'].items() if row['actIndex']>0}
    assert len(set(models.values())) == 28 and len(motion) == 8
    for i,row in enumerate(REGIONS,1):
        for prefix, builder in zip('fchlrms',row):
            assert models[prefix+str(i)] == builder.__name__
    for act in range(5):
        tones = {districts[k][4] for k,v in world['regions'].items() if v['actIndex']==act}
        assert len(tones) == 7
    meshes = geometry('vistas.glb',build,sweep)
    assert set(meshes) == set(models.values()) | {name+'_moving' for name in motion}
    assert ground.OUT.read_bytes() == ground.build()
    print('28 hitos, 8 partes móviles dentro del margen, 35 acabados y textura reproducible')
