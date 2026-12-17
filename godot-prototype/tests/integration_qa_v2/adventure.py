"""Offline data/art contracts. The companion SceneTree smoke exercises GDScript."""
import json
from pathlib import Path
import re
import sys
from xml.etree import ElementTree

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT/'tools/landscapes_c'))
import patina


def read(name):
    return (ROOT/'scripts'/name).read_text(encoding='utf-8')


def data(name, key):
    return json.JSONDecoder().raw_decode(read(name).split('const '+key+' := ', 1)[1])[0]


sky = data('landscapes_c/landscape.gd', 'SKY')
assert len(sky) == len(set(sky)) == 7
assert set(sky) == set(data('landscapes_c/profiles.gd', 'WEATHER'))
profiles = data('landscapes_c/profiles.gd', 'DISTRICTS')
assert {row[-1] for row in profiles.values()} == set(sky)
for name, expected in patina.build().items():
    assert (ROOT/'assets/edran_landscapes_c'/(name+'.png')).read_bytes() == expected
    assert f'uniform sampler2D {name} : repeat_enable, filter_linear_mipmap;' in read('landscapes_c/terrain.gdshader')
    assert f'set_shader_parameter("{name}"' in read('landscapes_c/landscape.gd')
print('2 texturas reproducibles, 7 climas,',len(profiles),'perfiles de paisaje')

assets = ROOT/'assets/edran_obsidian_c'
sheet = ElementTree.parse(assets/'insignia.svg').getroot()
ElementTree.parse(assets/'slider.svg')
keys = data('ui/obsidian/insignia.gd','SIGNS')
assert len(keys) == len(set(keys)) == 24
assert sheet.attrib['viewBox'] == '0 0 512 192'
tiles = list(sheet[0])
assert len(tiles) == len(keys)
for i, group in enumerate(tiles):
    assert group.attrib['transform'] == f'translate({i%8*64} {i//8*64})'
    assert len(group)
targets = read('arena.gd').split('func _pause_targets()',1)[1].split('func ',1)[0]
ids = re.findall(r'"(\w+)":',targets)
links = re.findall(r'\["(\w+)","', read('ui/pause_menu.gd'))
assert len(set(links)) == len(links) and set(ids) == set(links) <= set(keys), (ids,links)
print(len(tiles),'emblemas y',len(ids),'destinos de pausa sin duplicados')

# Bound the intended node boxes of the transit diagram, including its smallest
# legal canvas. Does not account for engine-specific font or DPI rounding.
graph = read('waypoint_view/route_graph.gd')
points = re.findall(r'"(\w+)":Vector2\(([^,]+),([^)]+)\)',graph.split('const POINTS :=')[1].split('}',1)[0])
assert len(points)==8
edges = data('waypoint_view/route_graph.gd','EDGES')
assert len(edges)==7 and {n for edge in edges for n in edge}=={p[0] for p in points}
cases = 0
for width in (360,390,440,640,900):
    for height in (174,196,315,720):
        w = min(136,max(72,width*.225))
        h = min(50,max(38,height*.19))
        boxes = []
        for key,x,y in points:
            u,v = float(x)*width,float(y)*height
            assert w/2<=u<=width-w/2 and h/2<=v<=height-h/2
            assert all(abs(u-a)>=w or abs(v-b)>=h for a,b in boxes), key
            boxes.append((u,v))
        cases += 1
print('8 nodos y 7 rutas,',cases,'tamaños de diagrama sin solapes teóricos')
