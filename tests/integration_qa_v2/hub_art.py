"""Manifest links, service coverage and SVG structure. No renderer required."""
from pathlib import Path
from xml.etree.ElementTree import parse
import json

root = Path(__file__).resolve().parents[2]


def read(name):
    return json.loads((root / "assets" / name / "manifest.json").read_text(encoding="utf-8"))


def check_svg(folder, file):
    path = root / "assets" / folder / file
    assert path.suffix == ".svg" and parse(path).getroot().tag == "{http://www.w3.org/2000/svg}svg", path


kits = read("edran_v2_hub_art_five_acts")["kits"]
assert len(kits) == 5 and {k["id"] for k in kits} == {f"hub/act-{i}" for i in range(5)}
assert all(len(k["size"]) == 3 and min(k["size"]) > 0 for k in kits)
ref = root / "scripts/world_v2/hub_service_placements/service_references.gd"
rows = json.loads(ref.read_text(encoding="utf-8").split("const DATA :=", 1)[1])["artRows"]
art = read("edran_hub_identity_v2")["rows"]
assert len(art) == len(rows) == len({r["sign"] for r in art}) == 30
assert {(r["act"], r["serviceId"], r["artId"]) for r in rows} == {
    (r["act"], r["serviceId"], r["id"]) for r in art}
for row in art:
    check_svg("edran_hub_identity_v2", row["sign"])
people = read("edran_npc_portraits_v2")["rows"]
assert {"herrero", "tablon", "joyero", "mercader", "mapa"} <= people.keys()
for person in people.values():
    for key in ("file", "contrastFile"):
        check_svg("edran_npc_portraits_v2", person[key])
print(f"{len(kits)} actos, {len(rows)} señales y {len(people)*2} retratos SVG verificados")
