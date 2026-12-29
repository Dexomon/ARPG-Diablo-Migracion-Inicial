"""Offline invariants on the JS oracle and Godot wiring, without starting Godot."""
import json
import math
from pathlib import Path

directory = Path(__file__).resolve().parent
scripts = directory.parents[1] / 'scripts'
rows = [json.loads(line) for line in (directory/'c125_expected.json.txt').read_text().splitlines()]
catalog = json.loads((scripts/'skill_core/catalog.json').read_text())
bench = (scripts/'integration_c/c125_build_bench.gd').read_text()
assert 'c125_expected' not in bench and 'FileAccess' not in bench
for call in ('_loot.generate(', '_loot.can_equip(', '_equipment.evaluate(', '_battle.encounter(',
             '_battle.attack_profile(', '_battle.outgoing_coefficient(', '_encounters.ttk(',
             '_combat.defense(', 'Loadout.select_rune(', 'Spec.compose(', 'Rules.quote_cast(', 'pool.tick('):
    assert call in bench, call
classes = {k if k != 'paladin' else 'paladín' for k in catalog}
assert len(rows) == 21 and len(classes) == 7
assert {(r['cls'], r['level']) for r in rows} == {(c,n) for c in classes for n in (10,35,70)}
for r in rows:
    cls, number = r['skillId'].split('/')
    assert cls == r['cls'].replace('í','i')
    assert catalog[cls]['resource']['name'] == r['resource']
    entry = catalog[cls]['skills'][int(number)]
    rune = entry['runes'][r['runeIndex']]
    assert rune['name'] == r['rune'] and entry['skill']['name'] == r['skill']
    assert max(entry['skill']['unlockLevel'],rune['unlockLevel']) <= r['level']
    assert set(r['ordinals']) == {'arma','casco','pecho','guantes','botas','anillo','amuleto'}
    ids = {*r['ordinals'].values(),r['spareOrdinal']}
    assert len(ids) == 8 and min(ids)>=0 and max(ids)<256
    assert len(r['before']) == 37 and r['before'].keys() == r['after'].keys() == r['delta'].keys()
    for key, value in r['delta'].items():
        assert math.isfinite(value) and r['after'][key]-r['before'][key] == value
    for m in (r['before'], r['after']):
        assert all(math.isfinite(v) and v>=0 for v in m.values())
        assert m['criticalHit'] >= m['normalHit'] > 0 and m['dps'] > 0
        assert m['physicalEhp'] >= m['health'] and m['elementalEhp'] >= m['health']
        assert m['resourceLeft'] + m['cost'] == 100 and m['resourceLeft'] <= m['recovery1s'] <= 100
        assert m['physicalMitigation'] <= .60 and m['elementalMitigation'] <= .50
    assert r['delta']['dps'] * r['delta']['ttk'] <= 0
for level in (10,35,70):
    targets = [r[p]['dps'] * r[p]['ttk'] for r in rows if r['level']==level for p in ('before','after')]
    assert all(math.isclose(x, targets[0], rel_tol=1e-12) for x in targets)
for key in ('dps','health','resistance'):
    assert min(r['delta'][key] for r in rows) < 0 < max(r['delta'][key] for r in rows)
print('C125 offline: 21 builds, 42 evaluations, 777 deltas, 3 common targets')
