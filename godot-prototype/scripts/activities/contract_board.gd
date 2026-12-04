extends RefCounted
## Tablero y recibos de muertes. El premio y su libro contable son externos.
const Rules := preload("activity_rules.gd")
const Catalog := preload("contract_catalog.gd")
const VERSION := "edran-contract-board-1"
const MAX_EVENTS := 4096
const STATE_KEYS := ["version", "seed", "boardId", "level", "offers", "active", "claimed", "eventIds"]
const EVENT_KEYS := ["id", "archetype", "activityId", "level", "elite"]

var _board_id := ""
var _seed := 0
var _level := 0
var _offers: Array[Dictionary] = []
var _offer_by_id: Dictionary = {}
var _active: Dictionary = {}
var _claimed: Array[String] = []
var _events: Dictionary = {}


func configure(seed: int, board_id: String, level: int) -> bool:
	if not _board_id.is_empty():
		return false
	var offers := Catalog.generate_offers(seed, board_id, level)
	if offers.is_empty():
		return false
	_install(seed, board_id, level, offers)
	return true


func accept(contract_id: String) -> bool:
	if not Rules.ascii_id(contract_id, 64) or not _offer_by_id.has(contract_id):
		return false
	if _active.has(contract_id) or _claimed.has(contract_id) or _active.size() >= 5:
		return false
	_active[contract_id] = 0
	return true


func record_defeat(event: Dictionary) -> bool:
	if _board_id.is_empty() or _events.size() >= MAX_EVENTS or not Rules.shape(event, EVENT_KEYS):
		return false
	if not Rules.ascii_id(event.id, 128) or _events.has(event.id):
		return false
	if not Rules.member(event.archetype, Rules.ARCHETYPES) or not Rules.member(event.activityId, Rules.LOCATIONS):
		return false
	if not Rules.integer(event.level, 1, 70) or typeof(event.elite) != TYPE_BOOL or event.elite != (event.archetype == "élite"):
		return false
	# Retener todos los recibos válidos, aunque no haya contrato coincidente.
	_events[event.id] = true
	for id in _active:
		var offer: Dictionary = _offer_by_id[id]
		if _active[id] >= offer.goal:
			continue
		var matches := false
		match offer.kind:
			"archetype":
				matches = event.archetype == offer.target
			"elite":
				matches = event.elite
			"activity":
				matches = event.activityId == offer.target
		if matches:
			_active[id] += 1
	return true


func quote_claim(contract_id: String) -> Dictionary:
	if not Rules.ascii_id(contract_id, 64) or not _active.has(contract_id):
		return {}
	var offer: Dictionary = _offer_by_id[contract_id]
	if _active[contract_id] != offer.goal:
		return {}
	return {"receiptId": "contract-result/" + contract_id, "contractId": contract_id,
		"source": "contrato", "rewardKind": offer.rewardKind, "level": offer.level}


func mark_claimed(contract_id: String, receipt_id: String) -> bool:
	var quote := quote_claim(contract_id)
	if quote.is_empty() or receipt_id != quote.receiptId:
		return false
	_active.erase(contract_id)
	_claimed.append(contract_id)
	return true


func snapshot() -> Dictionary:
	if _board_id.is_empty():
		return {}
	var active: Array[Dictionary] = []
	for id in _active:
		active.append({"id": id, "progress": _active[id]})
	return {"version": VERSION, "seed": _seed, "boardId": _board_id, "level": _level,
		"offers": _offers.duplicate(true), "active": active, "claimed": _claimed.duplicate(),
		"eventIds": _events.keys()}


func restore_state(input: Dictionary) -> bool:
	if not _board_id.is_empty() or not Rules.shape(input, STATE_KEYS):
		return false
	if typeof(input.version) != TYPE_STRING or input.version != VERSION or not Rules.ascii_id(input.boardId, 48):
		return false
	if not Rules.integer(input.seed, 0, Rules.MAX_SEED, true) or not Rules.integer(input.level, 1, 70, true):
		return false
	if typeof(input.offers) != TYPE_ARRAY or input.offers.size() != 5:
		return false
	if typeof(input.active) != TYPE_ARRAY or input.active.size() > 5 or typeof(input.claimed) != TYPE_ARRAY or input.claimed.size() > 5:
		return false
	if input.active.size() + input.claimed.size() > 5 or typeof(input.eventIds) != TYPE_ARRAY or input.eventIds.size() > MAX_EVENTS:
		return false
	var offers := Catalog._normalize_offers(input.offers, int(input.seed), input.boardId, int(input.level), true)
	if offers.is_empty():
		return false
	var goals: Dictionary = {}
	for offer in offers:
		goals[offer.id] = offer.goal
	var events: Dictionary = {}
	for id in input.eventIds:
		if not Rules.ascii_id(id, 128) or events.has(id):
			return false
		events[id] = true
	var active: Dictionary = {}
	for entry in input.active:
		if not Rules.shape(entry, ["id", "progress"]) or not Rules.ascii_id(entry.id, 64):
			return false
		if not goals.has(entry.id) or active.has(entry.id):
			return false
		if not Rules.integer(entry.progress, 0, mini(goals[entry.id], events.size()), true):
			return false
		active[entry.id] = int(entry.progress)
	var claimed: Array[String] = []
	for id in input.claimed:
		if not Rules.ascii_id(id, 64) or not goals.has(id) or active.has(id) or claimed.has(id):
			return false
		if events.size() < goals[id]:
			return false
		claimed.append(id)
	# Commit sólo después de verificar todo; reconstruir hojas propias.
	_install(int(input.seed), input.boardId, int(input.level), offers)
	_active = active
	_claimed = claimed
	_events = events
	return true


func _install(seed: int, board_id: String, level: int, offers: Array[Dictionary]) -> void:
	_seed = seed
	_board_id = board_id
	_level = level
	_offers = offers
	for offer in offers:
		_offer_by_id[offer.id] = offer
