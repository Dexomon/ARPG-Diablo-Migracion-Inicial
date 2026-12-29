"""Independent catalog arithmetic and wiring checks. No engine or UI execution."""
from pathlib import Path
import json
import math
import re

root = Path(__file__).resolve().parents[2] / "scripts"
catalog = json.loads((root/"skill_core/catalog.json").read_text())
rules = (root/"skill_core/skill_rules.gd").read_text()
panel = (root/"ui/skill_panel.gd").read_text()
runtime = (root/"integration/skill_runtime.gd").read_text()
card = (root/"integration_c/c120_skill_card.gd").read_text()
assert "var terms := cast_terms(" in rules and "Rules.cast_terms(" in card
assert "terms.cost" in rules and "terms.cooldownSeconds" in rules
assert "s.cost*plan.costScale" not in panel and "s.cooldownSeconds*plan.cooldownScale" not in panel
assert "Card.describe(plan, stats" in panel and "read_effective.call()" in panel
assert "skill_panel.read_effective=func(): return player.stat_preview" in (root/"arena.gd").read_text()
constants = dict(re.findall(r"const (\w+) := ([.0-9]+)", runtime))
assert float(constants["FLIGHT_SPEED_PX"])*float(constants["FLIGHT_SECONDS"])/float(constants["PIXELS_PER_METER"]) == 13.5
for key in ("FLIGHT_SPEED_PX","FLIGHT_SECONDS","WELL_PULL_PX","WELL_DAMAGE_PX","CHAIN_RADIUS_PX"):
    assert runtime.count(key) >= 2 and "Runtime." + key in card

def validate(classes):
    count = different = 0
    for cls in classes:
        entries = catalog[cls]["skills"]
        assert len(entries) == 20 and catalog[cls]["resource"]["name"]
        for row in entries:
            skill = row["skill"]
            for rune in [{}] + row["runes"]:
                mods = rune.get("modifiers", {})
                assert not rune or rune["skillId"] == skill["id"]
                for cr,cd in ((0,0),(.2,.15),(.35,.4)):
                    raw = skill["cost"]*mods.get("cost", 1)
                    seconds = skill["cooldownSeconds"]*mods.get("cd", 1)
                    cost = math.floor(raw*(1-cr)+.5)
                    time = seconds*(1-cd)
                    assert 0 <= cost <= math.floor(raw+.5) and 0 <= time <= seconds
                    different += cost != math.floor(raw+.5) or not math.isclose(time,seconds)
                    count += 1
    assert count == len(classes)*20*6*3
    print(classes, count, "reference terms,", different, "differ from unreduced")

if __name__ == "__main__":
    validate(["guerrero", "cazador"])
