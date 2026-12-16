"""Offline asset and layout checks. Uses only Python's standard library."""
import hashlib
import json
import re
import struct
import xml.etree.ElementTree as ET
import zlib
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
UI = ROOT / 'scripts/ui/obsidian'
ART = ROOT / 'assets/edran_obsidian_c'
FIELD = ROOT / 'scripts/expeditions_c'
gear = (UI / 'gear_art.gd').read_text(encoding='utf8')
hud = (FIELD / 'field_hud.gd').read_text(encoding='utf8')
readout = (FIELD / 'hud_readout.gd').read_text(encoding='utf8')


def literal(script, name):
    return json.JSONDecoder().raw_decode(script.split('const '+name+' := ')[1])[0]


def check_png(file):
    raw = file.read_bytes()
    assert raw.startswith(b'\x89PNG\r\n\x1a\n')
    offset = 8
    stream = bytearray()
    while offset < len(raw):
        n, tag = struct.unpack_from('>I4s', raw, offset)
        block = raw[offset+8:offset+8+n]
        assert zlib.crc32(tag+block) == struct.unpack_from('>I', raw, offset+8+n)[0]
        if tag == b'IHDR':
            assert struct.unpack('>IIBBBBB', block) == (1536,1024,8,6,0,0,0)
        if tag == b'IDAT':
            stream.extend(block)
        offset += n+12
    assert offset == len(raw) and tag == b'IEND'
    # Undo PNG filters only for alpha. Each RGBA row has a one-byte prefix.
    packed = zlib.decompress(stream)
    stride = 4*1536+1
    assert len(packed) == 1024*stride
    tiles = [bytearray() for _ in range(6)]
    prev = bytearray(1536)
    for y in range(1024):
        mode = packed[y*stride]
        assert mode in range(5)
        row = bytearray(packed[y*stride+4:(y+1)*stride:4])
        for x, encoded in enumerate(row):
            left = row[x-1] if x else 0
            up = prev[x]
            corner = prev[x-1] if x else 0
            if mode == 4:
                dl, du = abs(up-corner), abs(left-corner)
                dc = abs(left+up-2*corner)
                pred = left if dl <= min(du, dc) else (up if du <= dc else corner)
            else:
                pred = (0,left,up,(left+up)//2)[mode]
            row[x] = (encoded+pred) & 255
        prev = row
        for c in range(3):
            tiles[(y//512)*3+c].extend(row[512*c:512*(c+1)])
    for i, tile in enumerate(tiles):
        assert .05 < sum(a >= 128 for a in tile)/len(tile) < .65, (file, i)
        # Enough empty gutter to downsample the sprite without clipping it.
        assert max(tile[:512*8]+tile[-512*8:]) < 128
        assert max(max(tile[x::512]) for x in (*range(8), *range(504,512))) < 128
        yield hashlib.sha256(tile).digest()


weapons = (ROOT/'scripts/items/catalog.gd').read_text(encoding='utf8')
families = {row[0] for row in json.JSONDecoder().raw_decode(weapons.split('const WEAPONS = ')[1])[0]}
steel, arcane = [literal(gear,k) for k in ('STEEL','ARCANE')]
assert steel == ['mandoble','hacha','martillo','maza','daga','arco']
assert arcane == ['baculo','varita','guadana','garras','nudillos','arma']
assert set(steel+arcane) == families | {'arma'}
masks = {m for file in ('arms.png','relics.png') for m in check_png(ART/file)}
assert len(masks) == 12
for key in families:
    for i in range(3):
        assert (ROOT/'assets/edran_arsenal_c'/f'{key}_{i}.glb').is_file()
marks = literal((UI/'trade_sign.gd').read_text(encoding='utf8'), 'MOTIFS')
assert set(marks.values()) <= set(steel+arcane+literal(gear,'CELLS'))
assert marks['i1'] == marks['mercader'] == marks['mercader-shop'] == 'arma'
assert marks['i0'] == marks['herrero'] == marks['herrero-equipment'] == 'martillo'
print('12 distinct RGBA silhouettes with clear gutters, 11 families, 33 GLBs, consistent trade signs.')

catalog = json.loads((ROOT/'scripts/skill_core/catalog.json').read_text(encoding='utf8'))
names, colors = [literal(readout,k) for k in ('RESOURCE_NAMES','RESOURCE_COLORS')]
assert len(names)==7 and names.keys()==colors.keys()
for key, label in names.items():
    assert catalog[key.replace('í','i')]['resource']['name']==label
    assert re.fullmatch(r'#[0-9a-f]{6}',colors[key])
sizes = {'bezel':(248,216),'glass':(144,144),'spine':(1296,216),
         'elixir':(64,64),'strike':(64,64),'socket':(136,124)}
for name, size in sizes.items():
    file = ART/'hud'/(name+'.svg')
    assert str(file.relative_to(ROOT)).replace('\\','/') in hud
    svg = ET.parse(file).getroot()
    assert tuple(int(svg.get(k)) for k in ('width','height')) == size
    ids = {node.get('id') for node in svg.iter() if node.get('id')}
    assert set(re.findall(r'url\(#([^)]+)\)', file.read_text())) <= ids
    assert not any(node.tag.endswith(('script','image')) for node in svg.iter())
print('6 SVGs with local gradients, 7 class resources cross-checked with the skill catalog.')

# Check the projection against the map envelope in arena._fit_minimaps().
assert 'clampf((width-650.0)*.5-20.0,80.0,200.0)' in (ROOT/'scripts/arena.gd').read_text()
assert literal(readout,'HALF_WIDTH') == 396
for width in range(800,3441):
    side = min(200,max(80,(width-650)*.5-20))
    for campaign in (True,False):
        factor = min(1,(width/2-12-(side if campaign else 0))/396)
        right = width/2+396*factor
        assert right <= width-(side+12 if campaign else 12)+1e-6
        assert width-right >= 12-1e-6
        for i in range(6):
            center = width/2 + (-190+i*76)*factor
            normalized = (center-width/2)/factor
            assert (normalized+228)//76 == i
print('5282 width/layout combinations, 6 socket centers per layout. Independent geometry only.')
