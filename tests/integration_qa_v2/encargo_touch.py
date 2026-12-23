"""Offline geometry and wiring checks. Does not execute the Godot runtime."""
from pathlib import Path
from itertools import combinations
import json
import math
import re

root = Path(__file__).resolve().parents[2]
def read(name):
    return (root / "scripts" / (name + ".gd")).read_text(encoding="utf8")

pad = read("integration_c/encargo_touch_input")
deck = read("integration_c/encargo_touch_deck")
arena = read("arena")
player = read("player")
actions = read("input_actions")
def constant(name):
    return json.JSONDecoder().raw_decode(pad.split("const "+name+" := ")[1])[0]

circles = constant("COMBAT")
circles["interact"] = list(map(int, re.search(
    r'_circle\("interact",near-Vector2\((\d+),(\d+)\)\*scale,(\d+)\)', pad).groups()))
skills = constant("SKILLS")
assert skills == [f"skill_{i}" for i in range(1, 7)]
assert set(circles) == {*skills, "attack", "heal", "dodge", "interact"}
for key in [*circles, "skills_menu", "refuge", "inventory", "close_menu", "world_map", "local_map"]:
    assert f'"{key}"' in actions, key

assert "center+(i-1.5)*108*scale,near.y-157*scale" in pad and "Vector2(100,63)" in pad
assert "size.y-250*pad.scale" in deck and "Vector2(420,53)" in deck
assert "map.offset_bottom = 327*unit" in arena
sizes = [(1280,720), (960,540), (1024,768), (1920,1080), (2400,1080), (2560,1440)]
for width,height in sizes:
    unit = min(width/1280, height/720)
    w,h = width/unit,height/unit
    disks = {k:(w-x,h-y,r) for k,(x,y,r) in circles.items()}
    disks["move"] = 154,h-152,134
    rectangles = [
        (w/2-212,h-188.5,w/2+212,h-125.5),
        (w/2-210,h-250,w/2+210,h-197),
        (w/2-210,h-115,w/2+210,h-19),
        (w-196,151,w-20,327), (27,122,215,182)
    ]
    for key,(x,y,r) in disks.items():
        assert r <= x <= w-r and r <= y <= h-r, key
        for left,top,right,bottom in rectangles:
            assert math.hypot(max(left-x,0,x-right),max(top-y,0,y-bottom)) > r, key
    for a,b in combinations(disks,2):
        assert math.dist(disks[a][:2],disks[b][:2]) > disks[a][2]+disks[b][2], (a,b)

for path in re.findall(r'preload\("res://([^"]+)"\)',deck):
    assert (root / path).is_file(), path
for token in ["InputEventScreenTouch","InputEventScreenDrag","event.canceled",
              "NOTIFICATION_APPLICATION_PAUSED","NOTIFICATION_APPLICATION_FOCUS_OUT",
              "NOTIFICATION_WM_GO_BACK_REQUEST",'OS.has_feature("android")','_hud._icons[slot]']:
    assert token in deck
assert "Input.action_press" not in pad+deck and "InputMap." not in pad+deck
assert "TouchDeck.enabled()" in arena and "player.inventory_open!=open: _touch.pad.reset()" in arena
assert '_pressed("skill_%d" % (slot+1))' in player and "skill_runtime.cast(slot)" in player
assert 'touch_pad==null and not block_menu_click' in player and 'touch_pad.aim_until' in player
assert 'player.action_down(action)' in read("integration/skill_runtime")
assert '_hero.movement_input()' in read("integration_c/encargo_villages")
print("OK: 6 layouts, 11 disks, 6 skill slots, assets and input wiring (static)")
