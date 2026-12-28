"""Regenerate the C-only fixture from BACKLOG_C.csv, or check it offline."""
import argparse
import csv
import io
import json
import math
from collections import Counter
from pathlib import Path

root = Path(__file__).resolve().parents[2]
catalog = json.loads((root/"scripts/skill_core/catalog.json").read_text())
fixture = Path(__file__).with_suffix(".csv.txt")
columns = "batch task skill index level name modifiers baseCost cost baseCooldown cooldown".split()

def assignments(path):
    with path.open(encoding="utf-8-sig") as f:
        rows = [r for r in csv.DictReader(f, delimiter=";") if r["id"].startswith("RU-")]
    for row in rows:
        _, cls, i, j = row["id"].split("-")
        rune = catalog[cls]["skills"][int(i)]["runes"][int(j)]
        assert row["owner"] == "C" and rune["name"] in row["how"]
        assert rune["description"] in row["how"] and "nv. %d" % rune["unlockLevel"] in row["how"]
        assert all(f"{k}={v}" in row["how"] for k,v in rune["modifiers"].items())
        yield row["id"]

def render(ids):
    out = io.StringIO()
    writer = csv.writer(out, lineterminator="\n")
    writer.writerow(columns)
    for pos, key in enumerate(ids):
        _, cls, i, j = key.split("-")
        doc = catalog[cls]["skills"][int(i)]
        s, r = doc["skill"], doc["runes"][int(j)]
        assert r["skillId"] == s["id"] == f"{cls}/{i}" and r["index"] == int(j)
        m = r["modifiers"]
        assert 1 <= s["unlockLevel"] <= r["unlockLevel"] <= 70
        assert all(type(v) in (int,float) and math.isfinite(v) and v > 0 for v in m.values())
        assert set(m) <= {"m","r","inv","dur","cost","cd","pierce","pw"}
        assert r["description"] and r["name"] and not (r["behavior"] or r["element"])
        cost = math.floor(s["cost"] * m.get("cost",1) + .5)
        cd = s["cooldownSeconds"] * m.get("cd",1)
        writer.writerow([1+pos//50,key,s["id"],j,r["unlockLevel"],r["name"],
                         json.dumps(m,sort_keys=True,separators=(",",":")),s["cost"],cost,
                         s["cooldownSeconds"],round(cd,8)])
    return out.getvalue()

def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--backlog", type=Path)
    parser.add_argument("--write", action="store_true")
    args = parser.parse_args()
    if args.backlog:
        ids = list(assignments(args.backlog))
    else:
        with fixture.open(encoding="utf8") as f:
            ids = [row["task"] for row in csv.DictReader(f)]
    numeric = set()
    count = Counter()
    for cls, data in catalog.items():
        for i, doc in enumerate(data["skills"]):
            for j,r in enumerate(doc["runes"]):
                if r["behavior"] or r["element"]: continue
                numeric.add(f"RU-{cls}-{i}-{j}")
                count[tuple(sorted(r["modifiers"]))] += 1
    assert len(ids) == len(numeric) == 157 and set(ids) == numeric
    text = render(ids)
    if args.write:
        assert args.backlog
        fixture.write_text(text, encoding="utf8")
    assert text == fixture.read_text(encoding="utf8")
    spec = (root/"scripts/skill_execution_core/execution_spec.gd").read_text()
    assert spec.index("RuneContract.valid_pair") < spec.index("if not _support_cache.has(key)")
    reader = (root/"scripts/integration_c/c122_rune_reader.gd").read_text()
    assert "RuneContract.change(" in reader and "authority." not in reader
    print("157 assignments; batches 50,50,50,7;", dict(count))

if __name__ == "__main__":
    main()
