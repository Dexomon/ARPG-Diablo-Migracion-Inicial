extends RefCounted
## Index of pending trail cells. Each group owns a snapshot of its original
## cells, since Formation may move the source rows before activation.
## Live actors are intentionally not cached: their position changes each tick.
var _groups: Dictionary = {}
var _counts: Dictionary = {}

func clear() -> void:
	_groups.clear()
	_counts.clear()

func add_group(key: String, rows: Array, cell_for: Callable) -> void:
	assert(not _groups.has(key))
	var cells := {"": {}}
	for row in rows:
		var cell: Vector2i = cell_for.call(row.pos)
		var archetype: String = row.spawn.archetype
		if not cells.has(archetype):
			cells[archetype] = {}
		cells[""][cell] = true
		cells[archetype][cell] = true
	_groups[key] = cells
	for archetype in cells:
		if not _counts.has(archetype):
			_counts[archetype] = {}
		var counts: Dictionary = _counts[archetype]
		for cell in cells[archetype]:
			counts[cell] = int(counts.get(cell, 0)) + 1

func remove_group(key: String) -> void:
	if not _groups.has(key):
		return
	var cells: Dictionary = _groups[key]
	for archetype in cells:
		var counts: Dictionary = _counts[archetype]
		for cell in cells[archetype]:
			var count: int = counts[cell] - 1
			if count == 0:
				counts.erase(cell)
			else:
				counts[cell] = count
		if counts.is_empty():
			_counts.erase(archetype)
	_groups.erase(key)

func cells(archetype: String = "") -> Dictionary:
	var result := {}
	for cell in _counts.get(archetype, {}):
		result[cell] = true
	return result
