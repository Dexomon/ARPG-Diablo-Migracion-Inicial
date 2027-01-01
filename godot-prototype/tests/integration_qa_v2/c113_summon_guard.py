"""Offline catalog, placement contract and clock reference. Does not run Godot."""
from pathlib import Path
import json
import re

root = Path(__file__).resolve().parents[2]/"scripts"
ledger = (root/"integration/region_summon_ledger.gd").read_text()
rules = (root/"integration_c/c113_summon_rules.gd").read_text()
bridge = (root/"integration/region_scene_bridge.gd").read_text()
arena = (root/"arena.gd").read_text()


def constant(text, key):
    value = re.split(r"const "+key+r"\s*:?=\s*", text)[1]
    return json.JSONDecoder().raw_decode(value)[0]


cap = constant(ledger, "REGION_BUDGET")
count = constant(ledger, "SLOT_COUNT")
limit = constant(ledger, "MAX_PER_SLOT")
delays = constant(rules, "INITIAL_SECONDS")
cooldown = constant(ledger, "REPLACE_SECONDS")
eps = constant(rules, "TICK_EPSILON")
assert (cap,count,limit,delays,cooldown) == (48,3,3,[0,2,4],15)
assert "summons.due(region_journey.zone(),id,.20,region_journey.defeated)" in arena
assert "defeated(owner_id)" in bridge
register = bridge.split("func register_summon(")[1].split("func start_random_event")[0]
assert register.index("summons.commit(") < register.index("data.members.append(")
assert "_owners[zone][owner]" in ledger and "defeated.call(owner)" in ledger
assert "_region_counts[zone]" in ledger
assert 'owner.begins_with("summon/")' in rules
# Reproduce the original binary residual, then check the proposed tolerance.
residuals = []
for total in [*delays[1:],cooldown]:
    for rate in [5,10,30,60,120,144]:
        old = new = total
        for tick in range(1,int(rate*total)+1):
            old = max(0.,old-1/rate)
            new -= 1/rate
            if new <= eps:
                new = 0.
            assert (new == 0.) == (tick == rate*total)
        if rate == 5:
            residuals.append(old)
assert residuals[0] > 0 and residuals[2] > 0 and eps < 1e-6
roster = (root/"encounter_core/creature_catalog.gd").read_text()
zones = constant((root/"world_core/world_catalog.gd").read_text(),"DISPLAY_NAMES")
assert len(zones)==35
families = set()
receipts = set()
for zone in zones:
    kind,act = zone[0],int(zone[1])
    keys = constant(roster,"FIELD_ROSTERS")[act]
    if kind in "cm":
        keys = constant(roster,"CAVE_ROSTER")
    if kind in "hs":
        keys = constant(roster,"HOUSE_ROSTER")
    families.update(set(keys) & {"cultist","mage","ghost"})
    for n in range(1,cap+1):
        receipts.add(f"summon/{zone}/{n:03d}")
assert len(receipts)==1680 and families=={"cultist","mage","ghost"}
print("C113 reference: 35 regions, 1680 distinct candidate IDs, 18 clock cases; old residuals", residuals)
