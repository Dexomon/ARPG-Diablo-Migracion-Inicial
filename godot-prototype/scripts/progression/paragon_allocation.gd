extends RefCounted
## Canonical four Balance branches. Rank is the only point budget; no XP writes.
signal changed
const BRANCHES := ["ofensiva","defensiva","utilidad","dominio"]
var _progress
var _points := {"ofensiva":0,"defensiva":0,"utilidad":0,"dominio":0}
var _emitting := false

func _init(progression) -> void:
	_progress = progression

func snapshot() -> Dictionary:
	return _points.duplicate()

func available() -> int:
	var state: Dictionary = _progress.snapshot()
	var total: int = 0
	for branch in BRANCHES: total += _points[branch]
	return maxi(0,state.paragonRank-total) if state.level == 70 else 0

func assign(branch: String, amount: int = 1) -> bool:
	if _emitting or branch not in BRANCHES or amount <= 0 or amount > available(): return false
	_points[branch] += amount
	_emit()
	return true

func reset() -> bool:
	if _emitting or _points.values().all(func(n): return n == 0): return false
	for branch in BRANCHES: _points[branch] = 0
	_emit()
	return true

func _emit() -> void:
	_emitting = true
	changed.emit()
	_emitting = false

func restore_state(input: Dictionary) -> bool:
	if _emitting or _points.values().any(func(n): return n != 0) or input.size() != BRANCHES.size(): return false
	var remaining := available()
	var next := {}
	for branch in BRANCHES:
		var value: Variant = input.get(branch)
		if not (value is int or value is float) or not is_finite(value) or value < 0 or value > remaining or floor(value) != value: return false
		remaining -= int(value)
		next[branch] = int(value)
	_points = next
	return true
