extends RefCounted

const MASK := 0xffffffff
var state: int

# JSON.stringify escapes only control characters, quote and backslash in a JS string.
static func quoted(s: String) -> String:
	var result := "\""
	const ESC := {8:"\\b",9:"\\t",10:"\\n",12:"\\f",13:"\\r",34:"\\\"",92:"\\\\"}
	for ch in s:
		var n := ch.unicode_at(0)
		if ESC.has(n): result += ESC[n]
		elif n < 32: result += "\\u%04x" % n
		else: result += ch
	return result + "\""

static func suffix(context: Dictionary, ordinal: int) -> String:
	return "," + quoted(context.encounterId) + "," + quoted(context.rewardId) + "," + str(ordinal) + "]"

func _init(seed_value: int, key_suffix: String = "") -> void:
	# Reforja usa la semilla uint32 directamente; Loot siempre aporta su sufijo JSON.
	if key_suffix.is_empty():
		state = seed_value
		return
	state = hash_text("[" + str(seed_value) + key_suffix)

static func hash_text(text: String) -> int:
	var bytes := text.to_utf16_buffer()
	var hash_value := 2166136261
	for i in range(0, bytes.size(), 2):
		hash_value = ((hash_value ^ bytes.decode_u16(i)) * 16777619) & MASK
	return hash_value

func sample() -> float:
	state = (state + 0x6d2b79f5) & MASK
	var t := ((state ^ (state >> 15)) * (state | 1)) & MASK
	t = (t ^ (t + ((t ^ (t >> 7)) * (t | 61)))) & MASK
	return float(t ^ (t >> 14)) / 4294967296.0

func weighted(weights: Dictionary) -> Variant:
	var total := 0.0
	for w in weights.values(): total += w
	var x := sample() * total
	var last: Variant
	for key in weights:
		if weights[key] > 0:
			last = key
			if x < weights[key]: return key
		x -= weights[key]
	return last
