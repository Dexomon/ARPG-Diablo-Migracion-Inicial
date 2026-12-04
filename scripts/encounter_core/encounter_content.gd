extends RefCounted
## Composición pura sobre el layout v1; no redefine encuentros de Balance.
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const Validator = preload("res://scripts/region_core/region_validator.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const MAX_SEED := 4294967295
const KEYS := ["id", "x", "y", "archetype", "level"]


static func _integer(value: Variant, low: int, high: int) -> bool:
	return typeof(value) == TYPE_INT and value >= low and value <= high


static func _valid_spawn(region: Dictionary, spawn: Dictionary) -> bool:
	if spawn.size() != KEYS.size():
		return false
	for key in spawn:
		if typeof(key) != TYPE_STRING or not KEYS.has(key):
			return false
	if typeof(spawn.id) != TYPE_STRING or typeof(spawn.archetype) != TYPE_STRING:
		return false
	var id: String = spawn.id
	var prefix: String = "spawn/" + region.zoneId + "/"
	if id.length() != prefix.length() + 2 or not id.begins_with(prefix):
		return false
	var tens := id.unicode_at(prefix.length())
	var units := id.unicode_at(prefix.length() + 1)
	if tens < 48 or tens > 57 or units < 48 or units > 57 or (tens - 48) * 10 + units - 48 >= 48:
		return false
	if spawn.archetype.length() > 24 or not region.enemyArchetypes.has(spawn.archetype):
		return false
	return _integer(spawn.x, 1, 62) and _integer(spawn.y, 1, 62) \
		and _integer(spawn.level, region.minLevel, region.maxLevel)


static func _pick(seed: int, spawn: Dictionary, count: int) -> int:
	# FNV-1a uint32 sobre bytes UTF-8 canónicos, seguido de un paso LCG.
	# Sin String.hash, RNG global, reloj ni posición mutable de un iterador.
	var key := ("%d|%s|%s" % [seed, spawn.id, spawn.archetype]).to_utf8_buffer()
	var state: int = 2166136261
	for byte in key:
		state = ((state ^ byte) * 16777619) & MAX_SEED
	state = (1664525 * state + 1013904223) & MAX_SEED
	return (state * count) >> 32


static func resolve(zone_id: String, spawn: Dictionary, seed: int) -> Dictionary:
	if seed < 0 or seed > MAX_SEED:
		return {}
	var region := Regions.get_region(zone_id)
	if region.is_empty() or not _valid_spawn(region, spawn):
		return {}
	var candidates := Creatures.list_for_zone(zone_id, spawn.archetype)
	if candidates.is_empty():
		return {}
	var entry: Dictionary = candidates[_pick(seed, spawn, candidates.size())]
	return {"spawnId": spawn.id, "creatureId": entry.id, "role": entry.role,
		"modelKey": entry.modelKey, "patternId": entry.patternId, "tint": entry.tint,
		"archetype": spawn.archetype, "level": spawn.level}


static func compose(layout: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not Validator.validate(layout):
		return result
	for spawn in layout.spawns:
		var content := resolve(layout.zoneId, spawn, layout.seed)
		if content.is_empty():
			return []
		result.append(content)
	return result
