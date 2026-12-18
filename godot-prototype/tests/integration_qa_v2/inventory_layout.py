"""Check the slot and frame data outside Godot. The GUI test covers input."""
from itertools import combinations
import json
from pathlib import Path
import re
from xml.etree import ElementTree

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT/'scripts'
PANEL = (SOURCE/'items/inventory_panel.gd').read_text()
LAYOUT = (SOURCE/'ui/obsidian/inventory_layout.gd').read_text()


def literal(key, source=LAYOUT):
    return json.JSONDecoder().raw_decode(source.split('const '+key+' := ',1)[1])[0]


def inside(a,b):
    x,y,w,h = a
    u,v,s,t = b
    return x>=u and y>=v and x+w<=u+s and y+h<=v+t


def separate(a,b):
    x,y,w,h = a
    u,v,s,t = b
    return x+w<=u or y+h<=v or u+s<=x or v+t<=y


slots = literal('SLOTS', PANEL)
wells = literal('WELLS')
assert slots == list(wells) and len(slots) == 7
gear, bag = literal('GEAR'),literal('BAG')
assert all(inside(rect,gear) for rect in wells.values())
assert all(separate(a,b) for a,b in combinations(wells.values(),2))
assert all(separate(rect,[464,85,107,218]) for rect in wells.values())
assert wells['arma'][3] > wells['arma'][2]
assert wells['pecho'][1]>sum(wells['casco'][1::2])
assert wells['anillo'][0]<wells['pecho'][0]<wells['amuleto'][0]
assert gear[1]+gear[3]<bag[1]
assert 'inventory.capacity' in PANEL and 'inventory.equipment()' in PANEL
authority = (SOURCE/'items/inventory.gd').read_text()
capacity = int(re.search(r'var capacity: int = (\d+)',authority)[1])
cols,pitch,gap = (literal(k) for k in ['COLUMNS','PITCH','GAP'])
assert capacity==60 and cols==12 and capacity//cols==5
tiles = [[bag[0]+i%cols*pitch,bag[1]+i//cols*pitch,pitch-gap,pitch-gap] for i in range(capacity)]
assert all(inside(rect,bag) for rect in tiles)
assert all(separate(a,b) for a,b in combinations(tiles,2))
width,height,side = (literal(k) for k in ['WIDTH','HEIGHT','SIDE'])
board = [0,0,width,height]
assert inside(bag,board) and inside(gear,board)
for file in ('inventory_frame','inventory_cell'):
    svg = ElementTree.parse(ROOT/f'assets/edran_obsidian_c/{file}.svg').getroot()
    if file=='inventory_frame':
        assert svg.attrib['viewBox']==' '.join(map(str,board))
    assert all(not attr.endswith('href') for e in svg.iter() for attr in e.attrib)
for path in re.findall(r'preload\("res://([^"]+)"\)',LAYOUT):
    assert (ROOT/path).is_file(), path
for slug in ('guerrero','monje','cazador','arcanista','nigromante','paladin','asesino'):
    ElementTree.parse(ROOT/f'assets/edran_presentation/classes/{slug}_emblem.svg')
print('Equipo · 7 posiciones, 7 emblemas. Mochila · 60 casillas sin solapamiento.')
for w,h in [(960,540),(1280,720),(1920,1080),(2560,1080),(720,1280),(1024,768)]:
    stacked = w-24<(h-24)*1.10
    extent = width if stacked else width+side
    scale = min(1.25,(w-24)/extent,(h-24)/height)
    origin = (w-width*scale)/2 if stacked else w-12-width*scale
    x = origin+((width-386)/2 if stacked else -side)*scale
    y = (h-height*scale)/2
    panel = [origin,y,width*scale,height*scale]
    detail = [x,y+58*scale,386*scale,684*scale]
    assert inside(panel,[0,0,w,h]) and inside(detail,[0,0,w,h])
    assert inside(detail,panel) if stacked else separate(detail,panel)
    print(f'{w}×{h} · ficha {"superpuesta" if stacked else "lateral"} · casilla {(pitch-gap)*scale:.1f} px')
