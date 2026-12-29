"""Compare the execution metadata used by cards with selected runtime paths."""
import math
import re
from c120_cards import catalog, root, runtime, validate

classes = ["arcanista","paladin","asesino"]
validate(classes)
script = (root / "integration_c/c121_context.gd").read_text()
spec = (root / "skill_execution_core/execution_spec.gd").read_text()
kinds = {row["skill"]["legacyParams"].get("mx", row["skill"]["type"])
         for cls in classes for row in catalog[cls]["skills"]}
assert {"storm", "e_meteor", "e_blink", "e_summon", "beam", "shield", "ult_holy"} <= kinds
for name in ("SUMMON_SECONDS","SUMMON_RANGE_PX","METEOR_RADIUS_PX","BLINK_RADIUS_PX","BEAM_HALF_WIDTH"):
    assert runtime.count(name) > 1 and "Runtime." + name in script
assert "Runtime.level_power(level)" in script and '"power":level_power(level)' in runtime
assert 'length()<BEAM_HALF_WIDTH' in runtime and "halfWidthPx" not in script
width = float(re.search(r'const BEAM_HALF_WIDTH := ([.0-9]+)', runtime)[1])
assert math.isclose(2*width, 1.8)
assert 'info["shieldFraction"]=.3' in spec and '_set_shield(.3,p.dur)' in runtime
assert '"impactRadiusPx":45,"coefficient":2.2' in spec
assert "45.0/PIXELS_PER_METER,2.2*d.power" in runtime
assert "1.8*d.power" in runtime and '"impactRadiusPx":100,"coefficient":1.8' in spec
print("60 IDs;",len(kinds),"execution kinds; beam collision width",2*width)
