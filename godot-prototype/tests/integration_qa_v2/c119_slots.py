"""Catalog enumeration and wiring checks only. Runtime coverage in c119_slots.gd."""
import json
from pathlib import Path

scripts = Path(__file__).resolve().parents[2] / "scripts"
catalog = json.loads((scripts/"skill_core/catalog.json").read_text())
assert len(catalog) == 7
counts = dict(same=0, swap=0, replace=0)
for cls, data in catalog.items():
    skills = [r["skill"] for r in data["skills"]]
    ids = [skill["id"] for skill in skills]
    assert ids == [f"{cls}/{i}" for i in range(20)]
    assert all(s["cls"] == cls and 1 <= s["unlockLevel"] <= 70 for s in skills)
    assert skills[0]["unlockLevel"] == 1 and skills[1]["unlockLevel"] > 1
    assert data["skills"][0]["runes"][0]["unlockLevel"] > 1
    bar = ids[:6]
    for slot in range(6):
        for id in ids:
            result = bar.copy()
            if id in result:
                origin = result.index(id)
                result[origin] = bar[slot]
                kind = "swap" if slot != origin else "same"
            else:
                kind = "replace"
            result[slot] = id
            assert result[slot] == id and len(set(result)) == 6
            assert len(set(result) - set(bar)) == int(kind == "replace")
            counts[kind] += 1
assert counts == {"same":42, "swap":210, "replace":588}
panel = (scripts/"ui/skill_panel.gd").read_text()
assert "authority.assign(_slot, _id, _shown_revision)" in panel
assert "authority.select_rune(_id, i, _shown_revision)" in panel
assert "authority.snapshot().revision" not in panel
assert "authority.preview_assign(" in panel
authority = (scripts/"integration/skill_authority.gd").read_text()
assert authority.index("Loadout.validate(candidate,a)") < authority.index("_progression = progression")
assert "Loadout.assign(_state, slot, id, authority())" in authority
runtime = (scripts/"integration/skill_runtime.gd").read_text().split("func inspection(", 1)[1]
assert runtime.index("slot < 0 or slot >= 6") < runtime.index("state.slots[slot]")
print("140 skills, 840 reference selections", counts)
