extends RefCounted

signal changed(result: Dictionary)

const Reference = preload("res://scripts/progression/reference.gd")
const MAX_LEVEL := 70
const MAX_SAFE := 9007199254740991
# A single pathological input must never freeze the game thread.
const MAX_TRANSITIONS := 4096
var _curve: Callable
var _level: int = 1
var _rank: int = 0
var _xp: float = 0
var _total: float = 0
var _receipts: Dictionary = {}
var _emitting: bool = false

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
