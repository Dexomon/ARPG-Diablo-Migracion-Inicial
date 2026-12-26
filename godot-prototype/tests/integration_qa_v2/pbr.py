"""Offline PBR package checks. Add --pixels to re-bake all channels with NumPy and Pillow."""
import json
from pathlib import Path
import struct
import sys

ROOT = Path(__file__).resolve().parents[2]
DIR = ROOT/'assets/edran_landscapes_c/pbr'
SRC = ROOT/'scripts/landscapes_c'


def data(filename, name):
    code = (SRC/filename).read_text()
    return json.JSONDecoder().raw_decode(code.split('const '+name+' := ')[1])[0]


def package():
    spans = data('pbr.gd','REPEAT_METRES')
    tracks = data('pbr.gd','TRACKS')
    beds = data('pbr.gd','SOILS')
    zones = data('profiles.gd','DISTRICTS')
    assert len(zones)==39 and len(beds)==5 and len(spans)==7
    assert set(tracks)|set(beds.values()) == set(spans)
    assert all(spans[tracks[zone[0]]]>0 for zone in zones.values())
    shader = (SRC/'terrain.gdshader').read_text()
    assert 'PBR.bind(mat,' in (SRC/'landscape.gd').read_text()
    assert 'has_feature' not in (SRC/'pbr.gd').read_text()
    for layer in ('bed','track'):
        for kind in ('albedo','normal','orm'):
            sampler = layer+'_'+kind
            hints = shader.split('uniform sampler2D '+sampler+' : ')[1].split(';')[0]
            assert ('source_color' in hints) == (kind=='albedo')
            assert 'filter_linear_mipmap_anisotropic' in hints and 'repeat_enable' in hints
            assert 'texture('+sampler+',' in shader
    for output in ('NORMAL','ALBEDO','METALLIC','ROUGHNESS','SPECULAR','AO'):
        assert output+' =' in shader.split('void fragment()')[1]
    files = {DIR/f'{name}_{kind}.png' for name in spans for kind in ('albedo','normal','orm')}
    assert set(DIR.glob('*.png'))==files
    for path in files:
        with path.open('rb') as src:
            assert src.read(8)==b'\x89PNG\r\n\x1a\n'
            src.seek(16)
            assert struct.unpack('>IIBB',src.read(10))==(1024,1024,8,2)
    print('OK 21 RGB maps at 1024², 7 sets, 6 terrain samplers, 39 profiles')


def pixels():
    import numpy as np
    from PIL import Image
    sys.path.insert(0,str(ROOT/'tools/landscapes_c'))
    import bake_pbr
    for name in bake_pbr.MATERIALS:
        for kind,field in bake_pbr.material(name).items():
            with Image.open(DIR/f'{name}_{kind}.png') as img:
                rgb = np.asarray(img)
            assert np.isfinite(field).all() and field.min()>=0 and field.max()<=1
            assert np.array_equal(rgb,np.rint(field*255).astype(np.uint8))
            values = rgb.astype(np.float32)/255
            if kind=='normal':
                normal = values*2-1
                assert np.abs(np.linalg.norm(normal,axis=2)-1).max()<.007
                assert normal[:,:,2].min()>0 and normal[:,:,0].std()>.025
            if kind=='orm':
                ao,rough,metal = values.transpose(2,0,1)
                assert ao.min()>.43 and ao.min()<.94 and rough.std()>.01
                assert rough.min()>.17 and rough.max()<.99 and metal.max()==0
            for axis in (0,1):
                diffs = np.abs(values-np.roll(values,1,axis=axis))
                assert diffs.take(0,axis=axis).mean()<1.8*diffs.mean(), (name,kind,axis)
        print('OK',name,'pixels, tangent normals, ORM, borders')


if __name__=='__main__':
    package()
    if '--pixels' in sys.argv:
        pixels()
