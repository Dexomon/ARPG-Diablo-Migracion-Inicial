"""Offline checks of the shipped mesh data, palette reachability and footprint."""
import math
from landscapes import ROOT, geometry, literal
from understory import asset

script = 'scripts/landscapes_c/understory.gd'
profiles = literal('scripts/landscapes_c/profiles.gd','DISTRICTS')
species = literal(script,'SPECIES')
local = literal(script,'LOCAL')
plants = literal(script,'PLANTS')
regions = {zone: row for zone,row in profiles.items() if not zone.startswith('hub/')}
assert len(regions)==35 and set(local)<=regions.keys()
used = set()
for zone,row in regions.items():
    choices = local.get(zone, species[row[3]])
    assert len(set(choices))==2
    used.update(choices)

def limits(name, xyz):
    # Worst orientation, maximum instance scale and shader wind displacement.
    wind = 1.35*math.hypot(.044,.017) if name in plants else 0
    assert max(math.hypot(x,z)+wind for x,y,z in xyz)*1.15 < .68, name
    assert min(y for x,y,z in xyz)<=0<max(y for x,y,z in xyz)<.54, name
    assert max(y for x,y,z in xyz)*1.15<.57

models = geometry('understory.glb',asset,limits)
assert set(models)==used and set(plants)<=used
src = (ROOT/script).read_text()
assert 'size*0.5-0.68' in src and '0.75,1.15' in src
assert 'multi.use_custom_data = true' in src and 'MultiMeshInstance3D.new()' in src
assert 'func _process' not in src and 'Collision' not in src
assert 'mini(count,4 if mobile else 8)' in src
assert 'rng.seed = seed_base' in src and 'randf()' not in src.replace('rng.randf()', '')
integration = (ROOT/'scripts/landscapes_c/landscape.gd').read_text()
assert '_populate(layout,size,1.7,taken,true)' in integration
assert '_populate(projection.layout,projection.tileSize,2.0,taken)' in integration
assert '_veils.append_array(Understory.install' in integration
print('OK 35 perfiles regionales, dos especies por zona, huella y altura de los nueve modelos')
