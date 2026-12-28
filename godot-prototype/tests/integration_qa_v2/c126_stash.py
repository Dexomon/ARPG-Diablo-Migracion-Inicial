"""Static boundary and wiring checks. Transaction execution belongs to c126_stash.gd."""
from pathlib import Path
import re

root = Path(__file__).resolve().parents[2]
src = root / 'scripts'
panel = (src/'ui/stash_panel.gd').read_text()
tools = (src/'integration_c/c126_stash_tools.gd').read_text()
authority = (src/'workshop/workshop_authority.gd').read_text()
rules = (src/'stash_core/stash_rules.gd').read_text()
filters = (src/'stash_core/filter_rules.gd').read_text()
for path in re.findall('preload\\("res://([^"]+)"\\)', panel+tools):
    assert (root/path).is_file(), path
assert 'Filters.matches(row.item, config)' in tools and 'Filters.default_filter()' in tools
assert 'row.marked' in tools and 'a.item.id < b.item.id' in tools
assert 'visible_rows.sort_custom(' in tools and 'rows.sort_custom' not in tools.replace('visible_rows','')
assert not re.search(r'(authority|inventory)\.\w+', tools)
for key in ('RARITIES','QUALITIES','SLOTS','AFFIXES'):
    assert 'const '+key in filters
for op in set(re.findall(r'authority\.(\w+)\(', panel)):
    assert 'func '+op+'(' in authority, op
assert 'stash_execute(pending)' in panel and 'authority.set_favorite(id, mark)' in panel
assert 'fresh.revision != _snapshot.revision' in panel
assert 'fresh.characterId != _snapshot.characterId' in panel
assert 'authority.is_favorite(id) != _marked' in panel
assert 'list.set_item_metadata(i, row.item.id)' in panel
assert 'tools.filters_changed.connect(_render)' in panel
render = panel.split('func _render()')[1].split('func _toggle_favorite')[0]
for needle in ['_quote = {}', 'action.disabled = true', 'favorite.disabled = true','tools.project(_rows[side])']:
    assert needle in render
assert not any(x in render for x in ('inventory.', 'authority.', 'item_icon('))
assert 'quote!=quote_move(' in rules and 'stash_full' in rules and 'bag_full' in rules
for forbidden in ('_move_stash(', 'merchant_execute(', 'FileAccess.', 'user://', 'inventory.add('):
    assert forbidden not in panel+tools
print('C126 static: UI uses authoritative quote and commit, stable IDs and non-mutating filters')
