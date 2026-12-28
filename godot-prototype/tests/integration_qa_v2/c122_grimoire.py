"""Catalog coverage, source/consumer links and secondary-effect references."""
from c120_cards import validate, root, catalog, panel, runtime
import re

validate(["nigromante","monje"])
assert len(catalog) == 7
skills = {}
runes = set()
kinds = set()
for cls, data in catalog.items():
    assert len(data["skills"]) == 20
    for i, entry in enumerate(data["skills"]):
        s = entry["skill"]
        assert s["id"] == f"{cls}/{i}" and s["id"] not in skills
        skills[s["id"]] = s
        kinds.add(s["legacyParams"].get("mx", s["type"]))
        assert s["name"].strip() and s["cls"] == cls
        assert len(entry["runes"]) == 5
        for j, rune in enumerate(entry["runes"]):
            assert rune["skillId"] == s["id"] and rune["index"] == j
            assert rune["description"].strip() and rune["name"].strip()
            assert 1 <= rune["unlockLevel"] <= 70
            runes.add((s["id"], j))
assert len(skills) == 140 and len(runes) == 700
labels = set(re.findall(r'"([a-z_]+)":',panel.split("const KIND_LABELS=")[1].splitlines()[0]))
assert not {kind for kind in kinds-labels if not kind.startswith("ult_")}
notes = (root/"integration_c/c122_field_notes.gd").read_text()
reader = (root/"integration_c/c122_rune_reader.gd").read_text()
assert "Reader.compare(" in panel and "Rules.cast_terms(" in reader
assert "authority." not in reader and "_compare.button_pressed or not can_edit.call()" in panel
assert "effects.count(" in notes and "Runtime.SUMMON_SECONDS" in notes
assert 'for f in plan.fx: _effect(f,c,c.power)' in runtime
assert "plan.fx.has(" in reader and 'rune.modifiers.has("dur")' in reader
for index, count in ((2,1),(5,3)):
    row = catalog["nigromante"]["skills"][index]
    p = row["skill"]["legacyParams"]
    fx = p["fx"] if isinstance(p["fx"],list) else [p["fx"]]
    assert fx.count("summon") == count and p["dur"] == .1
    assert row["runes"][0]["modifiers"]["dur"] == 1.8
assert "const SUMMON_SECONDS := 12" in runtime
assert "const SIPHON_HEAL := .025" in runtime and "Runtime.SIPHON_HEAL" in notes
print(len(skills), "unique skills,", len(kinds), "kinds,", len(runes), "runes with labels")
