"""Offline catalog joins and disclosure reference. Does not execute GDScript."""
from pathlib import Path
from itertools import product
import json
import re

root = Path(__file__).resolve().parents[2]/"scripts"


def read(path):
    return (root/(path+".gd")).read_text()


def data(path, name):
    return json.JSONDecoder().raw_decode(read(path).split("const "+name+" := ")[1])[0]


creatures = "encounter_core/creature_catalog"
world = "world_core/world_catalog"
guide = "integration_c/campaign_field_guide"
index = "integration_c/c136_field_index"
view = read("collection_view/collection")
catalog = data("encounter_ecology_v2/ecology_data","DATA")
patterns = {row[0]:row[1] for row in data("encounter_core/attack_patterns","ROWS")}
shapes = data(index,"SHAPES")
assert set(shapes) == set(data(guide,"DODGE"))
assert set(data(index,"FILTERS")) == set(shapes) | {"","guardian"}
palette = data("region_core/region_catalog","PALETTES")
areas = data(world,"DISPLAY_NAMES")
known = {}
for entry in catalog["variants"].values():
    known[entry["creatureId"]] = entry["patternId"]
for i,row in enumerate(data(creatures,"BOSSES")):
    known[palette[i]+"-"+row[0]] = row[4]
assert len(known)==79 and len(areas)==35
links = set()
for region in areas:
    kind, act = region[0],int(region[1])
    roster = list(data(creatures,"FIELD_ROSTERS")[act])
    if kind in "cm":
        roster = data(creatures,"CAVE_ROSTER")
    if kind in "hs":
        roster = data(creatures,"HOUSE_ROSTER")
    if kind=="l":
        roster.append(data(creatures,"BOSSES")[act][0])
    for family in roster:
        identity = palette[act]+"-"+family
        assert identity in known
        links.add((region,identity))
assert {i for _,i in links}==set(known)
assert len(set(k.split("-",1)[1] for k in known))==27
for k,pattern in known.items():
    shape = patterns[pattern]
    assert ("disk" if shape in {"single","support"} else shape) in shapes
    if k in data("campaign_core/campaign_catalog","BOSSES"):
        assert [z[0] for z,i in links if i==k]==["l"]
# All visibility combinations for every association and every non-association.
count = 0
for zone,identity,seen,visited in product([*areas,"town","i0","i1","i2","i3"],known,[False,True],[False,True]):
    rows = {zone} if visited else set()
    if seen:
        rows.add(identity)
    linked = (zone,identity) in links and {zone,identity}.issubset(rows)
    if linked:
        assert zone[1] == str(palette.index(identity.split("-")[0]))
    if not seen or not visited:
        assert not linked
    count += int(linked)
assert count==len(links)
policy = read(index)
assert "if not known.has(row.id): continue" in policy
assert "if not _cards.has(a) or not _cards.has(b): return" in policy
assert "Guide.counter(" in policy and "World.list_neighbors(" in policy
assert "if not _field.matches(" in view and "_field.rebuild(_entries,_unlocked)" in view
assert "_trail.clear()" in view and "not _unlocked.has(row.id)" in view
assert not re.search(r"\.apply\(|\.claim\(|\.travel\(|\.record\(|FileAccess|func _process",policy+view)
print(f"C136 reference: {len(known)} variants, 27 families/guardians, {count} habitat links, 12640 disclosure cases")
