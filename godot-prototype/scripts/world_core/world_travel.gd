extends RefCounted
## Viaje lógico en dos fases. A conserva autoridad física y de persistencia.
const Catalog := preload("world_catalog.gd")
const VERSION := "edran-world-travel-1"
const MAX_RECEIPTS := 4096
const STATE_KEYS := ["version", "characterId", "currentZone", "discovered", "revision", "travelReceipts"]
const QUOTE_KEYS := ["receiptId", "characterId", "fromZone", "toZone", "mode",
	"gateId", "revision", "eventId"]

var _character_id := ""
var _current := ""
var _discovered: Array[String] = []
var _discovered_set: Dictionary = {}
var _revision := 0
var _receipts: Dictionary = {}
var _admin_travel := false
var _settlement_destination := ""

# Transient permit installed only after Arena verifies the discovered physical stop.
func permit_settlement(destination:String)->void:
	_settlement_destination=destination if _zone_id(destination) and Catalog.get_zone(destination).kind!="interior" else ""

# Session-local authority; never exported or restored. Only Arena enables it.
func enable_admin_travel() -> void:
	_admin_travel = true


func configure(character_id: String) -> bool:
	if not _character_id.is_empty() or not _ascii_id(character_id, 80):
		return false
	_character_id = character_id
	_current = "town"
	_discovered.append("town")
	_discovered_set["town"] = true
	return true


func snapshot() -> Dictionary:
	if _character_id.is_empty():
		return {}
	var receipts: Array[String] = []
	receipts.assign(_receipts.keys())
	return {"version": VERSION, "characterId": _character_id, "currentZone": _current,
		"discovered": _discovered.duplicate(), "revision": _revision, "travelReceipts": receipts}


func can_travel(to_id: String, mode: String) -> bool:
	if _character_id.is_empty() or _revision >= MAX_RECEIPTS or _current == to_id:
		return false
	if mode == "admin":
		return _admin_travel and _zone_id(to_id) and Catalog.get_zone(to_id).kind != "interior"
	if mode=="settlement":
		return not _settlement_destination.is_empty() and to_id==_settlement_destination
	if mode == "gate":
		return not Catalog.get_gate(_current, to_id).is_empty()
	if mode != "waypoint" or not _discovered_set.has(to_id):
		return false
	var source := Catalog.get_zone(_current)
	var destination := Catalog.get_zone(to_id)
	return (source.safe or source.kind == "field") and destination.kind in ["hub", "field"]


func quote_travel(to_id: String, mode: String, event_id: String) -> Dictionary:
	if not _ascii_id(event_id, 80) or not can_travel(to_id, mode):
		return {}
	var receipt := _receipt_id(_character_id, event_id)
	if _receipts.has(receipt):
		return {}
	var gate_id := ""
	if mode == "gate":
		gate_id = Catalog.get_gate(_current, to_id).id
	return {"receiptId": receipt, "characterId": _character_id, "fromZone": _current,
		"toZone": to_id, "mode": mode, "gateId": gate_id, "revision": _revision, "eventId": event_id}


func commit_travel(quote: Dictionary) -> bool:
	# Validar todas las hojas antes de comparar o acceder; no comparar árboles arbitrarios.
	if not _shape(quote, QUOTE_KEYS):
		return false
	if not _integer(quote.revision, 0, MAX_RECEIPTS, false):
		return false
	for key in ["receiptId", "characterId", "fromZone", "toZone", "mode", "gateId", "eventId"]:
		if typeof(quote[key]) != TYPE_STRING or quote[key].length() > 168:
			return false
	var expected := quote_travel(quote.toZone, quote.mode, quote.eventId)
	if expected.is_empty() or quote != expected:
		return false
	_current = expected.toZone
	if not _discovered_set.has(_current):
		_discovered.append(_current)
		_discovered_set[_current] = true
	_receipts[expected.receiptId] = true
	_revision += 1
	if expected.mode=="settlement": _settlement_destination=""
	return true


func restore_state(input: Dictionary, expected_character_id: String) -> bool:
	if not _character_id.is_empty() or not _ascii_id(expected_character_id, 80) or not _shape(input, STATE_KEYS):
		return false
	if typeof(input.version) != TYPE_STRING or input.version != VERSION:
		return false
	if not _ascii_id(input.characterId, 80) or input.characterId != expected_character_id:
		return false
	if not _zone_id(input.currentZone) or not _integer(input.revision, 0, MAX_RECEIPTS, true):
		return false
	var revision := int(input.revision)
	if typeof(input.discovered) != TYPE_ARRAY or input.discovered.size() < 1 or input.discovered.size() > 40:
		return false
	if typeof(input.travelReceipts) != TYPE_ARRAY or input.travelReceipts.size() != revision:
		return false
	if input.discovered.size() > revision + 1:
		return false

	var discovered: Array[String] = []
	var seen: Dictionary = {}
	for value in input.discovered:
		if not _zone_id(value) or seen.has(value):
			return false
		if discovered.is_empty():
			if value != "town":
				return false
		else:
			# Una primera visita sólo puede ocurrir a través de una puerta
			# desde una zona vista; waypoint nunca descubre destinos nuevos.
			var reachable_from_seen := false
			for predecessor in Catalog.list_neighbors(value):
				if seen.has(predecessor):
					reachable_from_seen = true
					break
			if not reachable_from_seen:
				return false
		discovered.append(value)
		seen[value] = true
	if not seen.has(input.currentZone):
		return false
	if revision == 0 and (input.currentZone != "town" or discovered.size() != 1):
		return false
	if revision > 0 and discovered.size() < 2:
		return false
	if revision == 1 and input.currentZone != discovered[1]:
		return false
	# Si todos los viajes son descubrimientos, el último es zona actual.
	if discovered.size() == revision + 1 and input.currentZone != discovered[-1]:
		return false

	var receipts: Dictionary = {}
	var prefix := "travel/" + expected_character_id + "/"
	for receipt in input.travelReceipts:
		if typeof(receipt) != TYPE_STRING or receipt.length() > prefix.length() + 80 or not receipt.begins_with(prefix):
			return false
		if not _ascii_id(receipt.substr(prefix.length()), 80) or receipts.has(receipt):
			return false
		receipts[receipt] = true

	# Confirmar únicamente tras recorrer todas las estructuras acotadas.
	_character_id = expected_character_id
	_current = input.currentZone
	_discovered = discovered
	_discovered_set = seen
	_revision = revision
	_receipts = receipts
	return true


static func _receipt_id(character_id: String, event_id: String) -> String:
	return "travel/" + character_id + "/" + event_id


static func _shape(value: Variant, keys: Array) -> bool:
	if typeof(value) != TYPE_DICTIONARY or value.size() != keys.size():
		return false
	for key in value:
		if typeof(key) != TYPE_STRING or not keys.has(key):
			return false
	return true


static func _ascii_id(value: Variant, max_length: int) -> bool:
	if typeof(value) != TYPE_STRING or value.length() < 1 or value.length() > max_length:
		return false
	for i in range(value.length()):
		var c: int = value.unicode_at(i)
		if not ((c >= 65 and c <= 90) or (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c in [58, 47, 95, 45]):
			return false
	return true


static func _integer(value: Variant, low: int, high: int, json: bool) -> bool:
	if typeof(value) == TYPE_INT:
		return value >= low and value <= high
	if json and typeof(value) == TYPE_FLOAT:
		return is_finite(value) and value >= float(low) and value <= float(high) and floor(value) == value
	return false


static func _zone_id(value: Variant) -> bool:
	return typeof(value) == TYPE_STRING and value.length() <= 4 and not Catalog.get_zone(value).is_empty()
