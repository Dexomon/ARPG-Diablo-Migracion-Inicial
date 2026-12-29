"""Offline catalog, sequential timing oracle and wiring. No Godot execution."""
import csv
import json
from collections import Counter
from decimal import Decimal as D
from pathlib import Path

root = Path(__file__).resolve().parents[2]
scripts = root / "scripts"
catalog = json.loads((scripts/"skill_core/catalog.json").read_text(), parse_float=D)
counts = Counter()
cases = 0
with Path(__file__).with_name("c123_runes.csv.txt").open(encoding="utf8") as data:
    for row in csv.DictReader(data):
        cls, i = row["skill"].split("/")
        entry = catalog[cls]["skills"][int(i)]
        rune = entry["runes"][int(row["index"])]
        if "cd" not in rune["modifiers"]:
            continue
        counts[cls] += 1
        base = D(entry["skill"]["cooldownSeconds"])
        changed = base * rune["modifiers"]["cd"]
        assert base == D(row["baseCooldown"]) and changed == D(row["cooldown"])
        assert row["cost"] == row["baseCost"] == str(entry["skill"]["cost"])
        for reduction in (D("0"), D(".25"), D(".75")):
            for first, second in ((base, changed), (changed, base)):
                a, b = first * (1-reduction), second * (1-reduction)
                gap = D(".36")
                assert a > gap and b > gap
                # At t=a+0.01 one charge is back, the other's clock already advanced.
                left = a - gap
                early = left - (a-gap+D(".01"))
                assert early < 0 and early+b == b-D(".01") > 0
                assert gap+left+b == a+b != 2*a
                cases += 1
assert len(counts) == 7 and sum(counts.values()) == 120 and cases == 720
runtime = (scripts/"integration/skill_runtime.gd").read_text()
helper = (scripts/"integration_c/c124_recharge.gd").read_text()
reader = (scripts/"integration_c/c122_rune_reader.gd").read_text()
panel = (scripts/"ui/skill_panel.gd").read_text()
assert 'Recharge.spend(_charge_recharge.get(q.skillId,{}),q.cooldownSeconds)' in runtime
assert '"left": current.get("left", seconds), "duration": seconds' in helper
assert 'recharge.left+=recharge.duration' in runtime
assert 'Recharge.change(' in reader and panel.count('Reader.describe(') == 2
assert 'describe(base, plan, stats)' in reader
print(dict(counts), cases, "offline timing cases")
