extends RefCounted
## Utilidades internas. No constituye API de escena.
const MAX_SAFE := 9007199254740991
const MAX_SEED := 4294967295
const CLASSES := ["guerrero", "cazador", "arcanista", "paladín", "asesino", "nigromante", "monje"]
const ARCHETYPES := ["frágil", "normal", "resistente", "élite", "minijefe", "jefe", "jefe de acto"]
const LOCATIONS := ["crypt", "ruins", "caverns", "arena", "rift", "extreme_rift", "region"]


static func shape(value: Variant, keys: Array) -> bool:
	if typeof(value) != TYPE_DICTIONARY or value.size() != keys.size():
		return false
	for key in value:
		if typeof(key) != TYPE_STRING or not keys.has(key):
			return false
	return true


static func integer(value: Variant, low: int, high: int, json: bool = false) -> bool:
	if typeof(value) == TYPE_INT:
		return value >= low and value <= high
	if json and typeof(value) == TYPE_FLOAT:
		return is_finite(value) and value >= float(low) and value <= float(high) and floor(value) == value
	return false


static func ascii_id(value: Variant, max_length: int) -> bool:
	if typeof(value) != TYPE_STRING or value.length() < 1 or value.length() > max_length:
		return false
	for i in range(value.length()):
		var c: int = value.unicode_at(i)
		if not ((c >= 65 and c <= 90) or (c >= 97 and c <= 122) or (c >= 48 and c <= 57) or c in [58, 47, 95, 45]):
			return false
	return true


static func member(value: Variant, choices: Array) -> bool:
	return typeof(value) == TYPE_STRING and value.length() <= 32 and choices.has(value)


class LocalRng:
	var state: int

	func _init(seed: int) -> void:
		state = seed

	func between(low: int, high: int) -> int:
		state = (1664525 * state + 1013904223) & 0xffffffff
		return low + ((state * (high - low + 1)) >> 32)
