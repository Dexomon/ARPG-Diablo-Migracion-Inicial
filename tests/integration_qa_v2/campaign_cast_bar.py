"""Offline HUD wiring, timings and font widths. Does not render a scene."""
from pathlib import Path
from math import ceil, floor
from json import JSONDecoder
from PIL import ImageFont

root = Path(__file__).resolve().parents[2]
source = root / "scripts"
bar = (source / "integration_c/campaign_cast_bar.gd").read_text()
actor = (source / "enemy.gd").read_text()
hud = (source / "hud.gd").read_text()
arena = (source / "arena.gd").read_text()
attacks = (source / "encounter_core/attack_patterns.gd").read_text()


def table(text, name):
    return JSONDecoder().raw_decode(text.split("const "+name+" := ")[1])[0]


assert arena.index("hud.refresh(player") < arena.index("hud.show_target(focus.inspection()")
assert "player.global_position" in hud and "_cast_bar.set_snapshot(info,_observer_position)" in hud
assert '"plan":attack_plan.duplicate()' in actor
assert "Attacks.contains(plan,point)" in bar
assert "MOUSE_FILTER_IGNORE" in bar
for forbidden in ("get_nodes_in_group", "receive_hit(", "global_position =", "create_timer", "load_threaded"):
    assert forbidden not in bar

titles, actions = table(bar, "TITLES"), table(bar, "ACTIONS")
assert set(actions)==set(titles)=={"line","arc","circle","disk","pulse"}
font_path = root/"assets/edran_obsidian_c/LiberationSans-Bold.ttf"
fonts = [ImageFont.truetype(str(font_path),s) for s in (13,11)]
measured = 0
for width in [210,230,260,310]:
    for kind in titles:
        for action in [actions[kind],"Fuera de área"]:
            caption = f"{titles[kind]} · {action}"
            assert min(font.getlength(caption) for font in fonts) <= width-72, caption
            measured += 1
for tenth in range(1,13):
    assert fonts[0].getlength(f"{tenth/10:.1f} s".replace(".",",")) < 43
rows = table(attacks, "ROWS")
durations = {row[2] for row in rows if row[1]!="support"} | {700,1050,1200}
samples = 0
for ms in sorted(durations):
    last = 0
    for left in range(ms,0,-1):
        progress = floor((1-left/ms)*100)
        assert last<=progress<=100
        assert 1<=ceil(left/100-1e-6)<=12
        last = progress
        samples += 1
print(f"Cast bar reference: {measured} font widths, {len(durations)} durations, {samples} timing samples")
