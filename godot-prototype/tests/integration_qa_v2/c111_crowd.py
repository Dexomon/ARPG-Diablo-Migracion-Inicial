"""Validate fixture geometry offline or check a complete capture from Godot."""
from pathlib import Path
from itertools import product
import argparse
import json
import re

root = Path(__file__).resolve().parents[2]
source = Path(__file__).with_suffix(".gd").read_text()
counts = [32, 64, 128, 256]
expected = set(product(counts, range(10)))


def capture(text):
    rows = {}
    for line in text.splitlines():
        if "C111 {" not in line:
            continue
        r = json.loads(line.split("C111 ", 1)[1])
        key = r["actors"], r["cycle"]
        assert key not in rows and not r["failures"], key
        assert r["samples"] == key[0]*150 and r["doors"] == key[0]//16
        assert 0 < r["telegraphSamples"] < r["samples"] and r["hits"] >= r["doors"]
        assert r["maxBodyError"] < .00001 and r["maxLift"] <= .381 and r["maxVy"] < .001
        assert r["staticContacts"] > 0 and r["peerContacts"] > 0
        rows[key] = r
    assert set(rows) == expected, expected.symmetric_difference(rows)
    end = re.findall(r'C111_END (\d+)/(\d+)', text)
    assert len(end) == 1 and end[0][0] == end[0][1] and int(end[0][0]) > 0
    print("engine WARNING lines", text.count("WARNING:"), "actor-frames with telegraph",
          sum(r["telegraphSamples"] for r in rows.values()))
    assert not re.search(r'(?:WARNING|ERROR):', text), "inspect engine diagnostics separately"


def offline():
    enemy = (root/"scripts/enemy.gd").read_text().split("func _physics_process(", 1)[1]
    lost = enemy.split("not is_instance_valid(target)", 1)[1].split("return", 1)[0]
    assert "velocity = Vector3.ZERO" in lost and 'visual.play("idle")' in lost
    assert "DENSITIES := " + str(counts) in source and "CYCLES := 10" in source
    solids = [tuple(map(float, r.split(","))) for r in re.findall(r"Rect2\(([^)]+)\)", source)]
    assert len(solids) == 3
    # Independent horizontal-ray oracle. In both directions, the door must
    # expose one target and the other lane must intercept the ray before it.
    def blocked(z):
        return any(x < 2 and x+w > -1.5 and y < z < y+h for x,y,w,h in solids)
    assert not blocked(0) and blocked(3.3) and blocked(-3.3)
    slots = [(-1.5, 0), (-1.5, 3.3)] + [(-4.2-j//5, (j%5-2)*1.6) for j in range(2,16)]
    total = 0
    for n, cycle in expected:
        for i in range(n):
            x,z = slots[i%16]
            assert abs(z)+.35 < 9 and x*x+z*z < 18**2
            for a,b,w,h in solids:
                assert max(a-x, x-a-w, 0)**2 + max(b-z, z-b-h, 0)**2 > .35**2
            assert all((x-u)**2+(z-v)**2 > .7**2 for u,v in slots[:i%16])
            total += 1
        assert 2+cycle < 16
    print("offline only:", len(expected), "layouts,", total, "spawns checked")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--log", type=Path)
    args = parser.parse_args()
    offline()
    if args.log:
        capture(args.log.read_text())
