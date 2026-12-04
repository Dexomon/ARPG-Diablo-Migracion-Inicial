extends RefCounted

const API_PATH := "res://loot/api.gd"
const VERSION := "2.0-007D.1"
const SLOTS := ["arma", "casco", "pecho", "guantes", "botas", "anillo", "amuleto"]
const UINT32_MAX := 4294967295
var _api: Script

# The sibling PR is optional while developing. Never emulate the canonical generator.
func enable() -> bool:
	if not ResourceLoader.exists(API_PATH):
		return false
	var candidate = load(API_PATH)
	if not candidate is Script:
		return false
	for method in ["generate", "verify_generated", "can_equip", "base_catalog", "rarity_probabilities"]:
		if not candidate.has_method(method):
			return false
	_api = candidate
	return true

func ready() -> bool:
	return _api != null

func generate(context: Dictionary, seed: Variant, ordinal: Variant = 0) -> Dictionary:
	if not ready() or not _uint32(seed) or not _uint32(ordinal):
		return {}
	var piece: Dictionary = _api.generate(context.duplicate(true), int(seed), int(ordinal))
	return piece.duplicate(true) if valid(piece) else {}

func valid(piece: Variant) -> bool:
	return ready() and piece is Dictionary and piece.get("rulesVersion") == VERSION and _api.verify_generated(piece)

func can_equip(piece: Dictionary, cls: String, level: int) -> bool:
	return valid(piece) and _api.can_equip(piece, cls, level)

func view(piece: Dictionary) -> Dictionary:
	if not valid(piece):
		return {}
	return {"id":piece.id, "slot":piece.slot, "baseId":piece.baseId, "name":piece.name,
		"requiredLevel":int(piece.requiredLevel), "ilvl":int(piece.ilvl),
		"displayRarity":piece.displayRarity, "quality":piece.quality,
		"naturalSockets":int(piece.naturalSockets), "maxSockets":int(piece.maxSockets)}

static func label_from_view(view_data: Dictionary) -> String:
	if view_data.is_empty():
		return "Pieza no disponible"
	return "%s · %s · Nv. %d / iLvl %d" % [view_data.name, view_data.displayRarity, view_data.requiredLevel, view_data.ilvl]

static func _uint32(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(value) and value >= 0 and value <= UINT32_MAX and floor(value) == value
