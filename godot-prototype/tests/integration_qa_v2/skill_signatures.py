"""Static cross-check for the runtime art book. Does not run the Godot renderer."""
from pathlib import Path
import json
import re

ROOT = Path(__file__).resolve().parents[2]
folder = ROOT / "scripts/expeditions_c/skills"
score = (folder / "score.gd").read_text(encoding="utf8")
stage = (folder / "stage.gd").read_text(encoding="utf8")
runtime = (ROOT / "scripts/integration/skill_runtime.gd").read_text(encoding="utf8")
catalog = json.loads((ROOT / "scripts/skill_core/catalog.json").read_text(encoding="utf8"))


def constant(name):
    return json.JSONDecoder().raw_decode(score.split(f"const {name} := ", 1)[1])[0]


def cases(source, indent):
    pattern = r'^\t{' + str(indent) + r'}((?:"\w+",?)+):'
    return set(re.findall(r'"(\w+)"', " ".join(re.findall(pattern, source, re.M))))


book, colors, elements = map(constant, ("BOOK", "COLORS", "ELEMENTS"))
motions = cases((folder / "motions.gd").read_text(), 3)
figures = cases((folder / "figures.gd").read_text().split("func companion(")[0], 2)
assert len(book) == 7 and book.keys() == catalog.keys()
assert all(len(pair) == 2 and all(re.fullmatch("#[0-9a-f]{6}", c) for c in pair)
           for pair in colors.values())
seals, scores, plans, kinds, forms, models = (set() for _ in range(6))
for family, rows in book.items():
    skills = catalog[family]["skills"]
    assert len(rows) == len(skills) == 20
    for index, (row, entry) in enumerate(zip(rows, skills)):
        skill = entry["skill"]
        uid = skill["id"]
        assert uid == f"{family}/{index}"
        motion, figure, palette, n, glyph = row
        assert motion in motions and figure in figures, (uid, motion, figure)
        assert palette in colors and type(n) is int and 1 <= n <= 12
        forms.add(motion)
        models.add(figure)
        kinds.add(skill["legacyParams"].get("mx", skill["type"]))
        # A reversed stroke or a lifted pen alone must not count as a new seal.
        lines = set()
        for path in glyph.split():
            assert re.fullmatch(r"(?:[0-9]{2}){2,}", path), (uid, path)
            points = re.findall("..", path)
            lines.update(tuple(sorted((a, b))) for a, b in zip(points, points[1:]) if a != b)
        assert len(lines) >= 3 and lines not in seals, (uid, glyph)
        seals.add(frozenset(lines))
        key = (motion, palette, n)
        assert key not in scores, (uid, key)
        scores.add(key)
        plans.add((uid, -1))
        assert len(entry["runes"]) == 5
        for i, rune in enumerate(entry["runes"]):
            assert rune["skillId"] == uid and rune["index"] == i
            if rune["element"]:
                assert elements[rune["element"]] in colors
            plans.add((uid, i))

assert len(plans) == 840
events = cases(stage.split("match event.kind:", 1)[1].split("func track_status")[0], 2)
calls = set(re.findall(r'_ink\.(?:pulse|link)\("(\w+)"', runtime))
assert calls | {"echo", "cast", "explosion", "pull", "knock", "haste", "ward",
                "fire", "poison", "blocked", "guard", "break", "critical", "hit"} <= events
contacts = (folder / "figures.gd").read_text().split("func contact(")[1]
assert cases(contacts, 2) == set(book)
assert kinds == set(re.findall(r'"(\w+)"', "\n".join(
    line for line in (ROOT / "scripts/skill_execution_core/execution_spec.gd").read_text().splitlines()
    if line.startswith(("const TYPES=", "const MAPPED_MX=")))))
assert '"look":_ink.style' in runtime and "_ink.style=job.look" in runtime
assert "_ink.resume_anchor(f.mesh)" in runtime and "_ink.clear()" in runtime
assert "SphereMesh" not in runtime and "CylinderMesh" not in runtime
for source in folder.glob("*.gd"):
    text = source.read_text(encoding="utf8")
    for path in re.findall(r'(?:extends |preload\()"res://([^"]+)"', text):
        assert (ROOT / path).is_file(), path
    assert not re.search(r'\b(rand\w*|receive_hit|move_and_collide|create_timer|_physics_process|_process|intersect_ray)\(', text)
    assert not re.search(r'\.skill_(?:mark|slow|stun)\s*=(?!=)', text)
print(f"{len(book)} clases, {len(kinds)} tipos, {len(scores)} firmas y {len(seals)} sellos distintos, "
      f"{len(forms)} movimientos, {len(models)} figuras, {len(plans)} planes de catálogo.")
