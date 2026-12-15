"""Static references in the Expediciones scene and its two hub checks."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[2]
queue = [root / p for p in ("tools/world_v2/expedition.tscn",
                           "tests/integration_qa_v2/hub_directory.gd",
                           "tests/integration_qa_v2/hub_trade.gd")]
seen, resources = set(), set()
pattern = re.compile(r'(?:preload\(\s*|^extends\s+|\bpath=)"([^"]+)"', re.M)
while queue:
    current = queue.pop()
    if current in seen:
        continue
    seen.add(current)
    text = current.read_text(encoding="utf-8")
    for link in pattern.findall(text):
        target = (root / link[6:] if link.startswith("res://") else current.parent / link).resolve()
        assert root in target.parents and target.is_file(), (current, link)
        resources.add(target)
        if target.suffix in (".gd", ".tscn", ".tres"):
            queue.append(target)

contracts = {
    "scripts/loot_progression_v2/hub_services.gd":
        ["enable_trade", "open_station", "station_ids", "close", "detach"],
    "scripts/integration/world_v2_rewards.gd":
        ["compare_offer", "workshop_owner", "capture_verified", "restore_character"],
    "scripts/workshop/workshop_authority.gd":
        ["bind_stash_access", "stash_snapshot", "stash_execute", "stash_quote", "merchant_piece",
         "merchant_execute", "merchant_receipt", "merchant_snapshot", "preview_merchant"],
    "scripts/items/inventory.gd": ["bag_count", "stash_count", "is_stashed"],
    "scripts/ui/merchant_panel.gd": ["toggle"],
    "scripts/ui/stash_panel.gd": ["toggle"],
}
for path, required in contracts.items():
    file = root / path
    assert file in seen, path
    methods = set(re.findall(r"^func (\w+)\(", file.read_text(encoding="utf-8"), re.M))
    assert not set(required) - methods, (path, set(required) - methods)
print(f"{len(seen)} archivos recorridos, {len(resources)} referencias únicas y "
      f"{sum(map(len,contracts.values()))} métodos declarados")
