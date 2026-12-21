extends RefCounted

signal changed(result: Dictionary)

const Reference = preload("res://scripts/progression/reference.gd")
const MAX_LEVEL := 70
const MAX_SAFE := 9007199254740991
# A single pathological input must never freeze the game thread.
const MAX_TRANSITIONS := 4096
const MAX_RESTORED_RANK := 100000
var _curve: Callable
var _level: int = 1
var _rank: int = 0
var _xp: float = 0
var _total: float = 0
var _receipts: Dictionary = {}
var _emitting: bool = false
var _test_level_enabled := false

func _init(curve: Callable = Callable()) -> void:
	_curve = curve if curve.is_valid() else Reference.required

func _required(level: int, rank: int) -> float:
	if not _curve.is_valid():
		return NAN
	var value: Variant = _curve.call("level", level) if level < MAX_LEVEL else _curve.call("paragon", rank)
	if not (value is float or value is int) or not is_finite(value) or value < 1 or value > MAX_SAFE or floor(value) != value:
		return NAN
	return float(value)

func snapshot() -> Dictionary:
	var threshold := _required(_level, _rank)
	return {"level": _level, "paragonRank": _rank, "xp": _xp,
		"required": threshold if is_finite(threshold) else 0.0,
		"totalXp": _total, "phase": "level" if _level < MAX_LEVEL else "paragon",
		"receiptCount": _receipts.size()}

func has_receipt(event_id: String) -> bool:
	return _receipts.has(event_id)

# Only the authority that validates an encounter may call this. A receipt is local
# to one character/session. Invalid grants are atomic and do not consume the ID.
func grant(event_id: String, amount: Variant) -> Dictionary:
	if _emitting or event_id.strip_edges().is_empty() or event_id.length() > 160 or _receipts.has(event_id):
		return {}
	if not (amount is int or amount is float) or not is_finite(amount) or amount <= 0 or amount > MAX_SAFE:
		return {}
	var total: float = _total + float(amount)
	var carry: float = _xp + float(amount)
	if not is_finite(total) or total > MAX_SAFE or total <= _total or carry <= _xp:
		return {}
	var level := _level
	var rank := _rank
	var transitions := 0
	var needed := _required(level, rank)
	while true:
		if not is_finite(needed):
			return {}
		if carry < needed:
			break
		if transitions >= MAX_TRANSITIONS:
			return {}
		carry -= needed
		if level < MAX_LEVEL:
			level += 1
		elif rank < MAX_SAFE:
			rank += 1
		else:
			return {}
		transitions += 1
		needed = _required(level, rank)
	var result := {"eventId": event_id, "amount": float(amount),
		"levelUps": level - _level, "paragonUps": rank - _rank}
	_level = level
	_rank = rank
	_xp = carry
	_total = total
	_receipts[event_id] = true
	result["state"] = snapshot()
	_emitting = true
	changed.emit(result.duplicate(true))
	_emitting = false
	return result

func export_state() -> Dictionary:
	return {"level":_level,"paragonRank":_rank,"xp":_xp,"totalXp":_total,"receipts":_receipts.keys()}

# Fresh authority only. Recompute canonical thresholds from the total, rather
# than trusting stored level/rank. Never emit until the complete profile loads.
func restore_state(input: Dictionary) -> bool:
	if _total != 0 or not _receipts.is_empty() or _emitting: return false
	var total: Variant = input.get("totalXp")
	var xp_value: Variant = input.get("xp")
	var level_value: Variant = input.get("level")
	var rank_value: Variant = input.get("paragonRank")
	var receipts: Variant = input.get("receipts")
	for value in [total,xp_value,level_value,rank_value]:
		if not (value is int or value is float) or not is_finite(value) or value < 0 or value > MAX_SAFE: return false
	if level_value < 1 or level_value > MAX_LEVEL or floor(level_value) != level_value or floor(rank_value) != rank_value: return false
	if not receipts is Array or receipts.size() > 100000 or ((total == 0) != receipts.is_empty()): return false
	var seen := {}
	for id in receipts:
		if not id is String or id.strip_edges().is_empty() or id.length() > 160 or seen.has(id): return false
		seen[id] = true
	if rank_value > MAX_RESTORED_RANK or (level_value < MAX_LEVEL and rank_value != 0): return false
	var spent := 0.0
	for l in range(1,int(level_value)):
		var threshold := _required(l,0)
		if not is_finite(threshold): return false
		spent += threshold
	for r in range(int(rank_value)):
		var threshold := _required(MAX_LEVEL,r)
		if not is_finite(threshold): return false
		spent += threshold
	var needed := _required(int(level_value),int(rank_value))
	if not is_finite(needed) or xp_value >= needed or absf(spent+xp_value-total) > maxf(0.000001,total*1e-12): return false
	_level = int(level_value)
	_rank = int(rank_value)
	_xp = float(xp_value)
	_total = float(total)
	_receipts = seen
	return true

## Only Admin's isolated, non-saving in-game session invokes this.
## Recompute from the existing curve, never fake stats or ordinary kill receipts.
func test_level_total(target: int) -> float:
	if target < 1 or target > MAX_LEVEL or _emitting: return NAN
	var total := 0.0
	for l in range(1,target):
		var needed := _required(l,0)
		if not is_finite(needed) or total+needed>MAX_SAFE: return NAN
		total += needed
	return total

func enable_test_level() -> void:
	_test_level_enabled=true

func set_test_level(target: int) -> bool:
	if not _test_level_enabled: return false
	if target==_level: return true
	var total := test_level_total(target)
	if not is_finite(total): return false
	var old := _level
	var old_rank := _rank
	# Keep historical IDs spent; the modified session is never serialized.
	_level = target
	_rank = 0
	_xp = 0.0
	_total = total
	_emitting = true
	changed.emit({"eventId":"admin/test-level","amount":0.0,"levelUps":target-old,"paragonUps":-old_rank,"state":snapshot()})
	_emitting = false
	return true
