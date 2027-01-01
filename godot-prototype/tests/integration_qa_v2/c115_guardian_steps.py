"""Cross-check live catalogs and bound movement numerically. No engine simulation."""
from pathlib import Path
from itertools import product
from math import cos, hypot, sin
import json

root = Path(__file__).resolve().parents[2] / "scripts"


def table(path, name):
    return json.JSONDecoder().raw_decode((root / path).read_text().split("const "+name+" := ")[1])[0]


source = (root / "integration_c/c115_guardian_steps.gd").read_text()
enemy = (root / "enemy.gd").read_text()
styles = table("integration_c/c115_guardian_steps.gd", "STEPS")
ids = table("campaign_core/campaign_catalog.gd", "BOSSES")
catalog = table("encounter_core/creature_catalog.gd", "BOSSES")
patterns = {r[0]: r for r in table("encounter_core/attack_patterns.gd", "ROWS")}
assert set(styles) == set(ids) | {"wandering"} and len(ids) == len(catalog) == 5
assert len(set(map(tuple, styles.values()))) == 6

cases = 0
windows = 0
for key, row in [*zip(ids, catalog), ("wandering", None)]:
    angle, span, window, retreat = styles[key]
    assert 0 <= angle < .8 and span > .35 and 0 <= window < .6 and 0 <= retreat <= 1
    if row:
        assert key.endswith("-"+row[0])
    choices = [patterns[row[4]]] if row else list(patterns.values())
    for pat in choices:
        # Match EncounterAttack.spec for support, which falls back to melee.
        wind, recovery = pat[2]/1000, pat[3]/1000
        if pat[1] == "support":
            wind, recovery = (1.05, 1.2) if row else (.70, .55)
        assert recovery - .32*wind > window
        for rate, slow, speed in product([15, 30, 60, 144], [1, .4], [1.8, 2.52, 4]):
            step = 1/rate
            remaining = recovery
            traveled = 0
            while remaining > 0:
                if remaining <= window:
                    traveled += min(remaining, step)*.70*speed*slow
                remaining -= step
            assert traveled <= window*.70*speed*slow + 1e-8
            assert (traveled > 0) == (window > 0)
            windows += 1
    for sign, blocked, i in product([-1, 1], [True, False], range(281)):
        gap = i/10
        t = max(0, min(1, (gap-.35)/(span-.35)))
        turn = 0 if blocked else sign*angle*t*t*(3-2*t)
        assert cos(turn) > .70 and abs(hypot(sin(turn),cos(turn))-1) < 1e-8
        if blocked or gap <= .35:
            assert turn == 0
        cases += 1

assert 'desired=1 if event_kind=="wandering_boss"' in (root / "integration/region_population.gd").read_text()
assert '["wanderingBoss"]=true' in (root / "integration/region_scene_bridge.gd").read_text()
assert 'if _guardian_steps!=null and not _phase_pulse_attack and not _phase_pulse_pending' in enemy
assert '_guardian_steps.recovery(self,timer,delta)' in enemy
assert 'if _guardian_steps!=null and _follow_through<=0' in enemy
assert '_guardian_steps.reset()' in enemy.split('func _defeat()')[1].split('func ')[0]
assert 'body.test_move(' in source and '_outbound = false' in source
for forbidden in ('global_position =', 'move_and_slide(', 'receive_hit(', 'attack_plan', 'damage_amount', 'add_child('):
    assert forbidden not in source
print(f"C115 OK · 5 guardianes y errante · {cases} direcciones y {windows} recuperaciones de referencia")
