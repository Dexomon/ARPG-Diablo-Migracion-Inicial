extends RefCounted
## Autoridad de objetivos; reloj y muertes provistos por escena. Sin premios.
const Rules := preload("activity_rules.gd")
const Catalog := preload("activity_catalog.gd")
const MAX_REGISTERED := 512
const MAX_ALIVE := 64
const TARGET := 1000

var _context: Dictionary = {}
var _entry := ""
var _start := 0
var _last := 0
var _limit := 0
var _progress := 0
var _guardian_id := ""
var _state := ""
var _reason := ""
var _registered: Array[Dictionary] = []
var _indexes: Dictionary = {}
var _alive := 0
var _result: Dictionary = {}


func configure(context: Dictionary, entry_receipt: String, start_ms: int) -> bool:
	if not _context.is_empty() or start_ms < 0 or start_ms > Rules.MAX_SAFE - Catalog.EXTREME_LIMIT_MS:
		return false
	var quote := Catalog.entry_quote(context)
	if quote.is_empty() or context.activityType == "contract" or entry_receipt != quote.receiptId:
		return false
	_context = quote.context
	_entry = entry_receipt
	_start = start_ms
	_last = start_ms
	_limit = quote.timeLimitMs
	_state = "active"
	return true


func register_spawn(spawn_id: String, archetype: String, guardian: bool) -> bool:
	if _state != "active" or not Rules.ascii_id(spawn_id, 64) or _indexes.has(spawn_id):
		return false
	if not Rules.member(archetype, Rules.ARCHETYPES) or _registered.size() >= MAX_REGISTERED or _alive >= MAX_ALIVE:
		return false
	if not _guardian_id.is_empty():
		return false
	if guardian:
		if _progress != TARGET or archetype != "jefe":
			return false
	else:
		if _progress == TARGET or archetype == "jefe":
			return false
	_indexes[spawn_id] = _registered.size()
	_registered.append({"id": spawn_id, "archetype": archetype, "guardian": guardian, "defeated": false})
	_alive += 1
	if guardian:
		_guardian_id = spawn_id
	return true


func advance(now_ms: int) -> bool:
	if not _valid_clock(now_ms):
		return false
	_tick(now_ms)
	return true


func record_defeat(spawn_id: String, now_ms: int) -> bool:
	# Primero verificar identidad y reloj. Un evento inválido no avanza tiempo.
	if not _valid_clock(now_ms) or not Rules.ascii_id(spawn_id, 64) or not _indexes.has(spawn_id):
		return false
	var index: int = _indexes[spawn_id]
	var spawn: Dictionary = _registered[index]
	if spawn.defeated:
		return false
	if not _tick(now_ms):
		# Reloj válido en deadline: transición timeout, no contar esta muerte.
		return false
	spawn.defeated = true
	_alive -= 1
	if spawn.guardian:
		_finish(true, "guardian")
	else:
		_progress = mini(TARGET, _progress + (80 if spawn.archetype == "élite" else 25))
	return true


func abandon(now_ms: int, reason: String) -> bool:
	if reason not in ["abandon", "player_defeated"] or not _valid_clock(now_ms):
		return false
	if _tick(now_ms):
		_finish(false, reason)
	return true


func snapshot() -> Dictionary:
	if _context.is_empty():
		return {}
	var elapsed := _last - _start
	return {"version": "edran-rift-1", "context": _context.duplicate(true), "entryReceipt": _entry,
		"startMs": _start, "lastMs": _last, "elapsedMs": elapsed,
		"remainingMs": maxi(0, _limit - elapsed) if _limit > 0 else 0,
		"progressUnits": _progress, "guardianReady": _progress == TARGET, "guardianId": _guardian_id,
		"state": _state, "reason": _reason, "registered": _registered.duplicate(true), "result": result()}


func result() -> Dictionary:
	return _result.duplicate(true)


func _valid_clock(now_ms: int) -> bool:
	return _state == "active" and now_ms >= _last and now_ms <= Rules.MAX_SAFE


func _tick(now_ms: int) -> bool:
	_last = now_ms
	if _limit > 0 and _last - _start >= _limit:
		_finish(false, "timeout")
		return false
	return true


func _finish(won: bool, reason: String) -> void:
	_state = "won" if won else "failed"
	_reason = reason
	var meta := Catalog.get_type(_context.activityType)
	_result = {"version": "edran-activity-result-1", "runId": _context.runId,
		"receiptId": "activity-result/" + _context.runId, "activityType": _context.activityType,
		"source": meta.source, "tier": _context.tier, "inTime": won and _limit > 0,
		"won": won, "reason": reason, "elapsedMs": _last - _start, "context": _context.duplicate(true)}
