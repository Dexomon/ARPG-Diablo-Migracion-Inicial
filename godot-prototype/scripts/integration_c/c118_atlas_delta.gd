extends RefCounted
## Presentation only. Compare fully evaluated snapshots including equipment and caps.
const Details = preload("res://scripts/atlas_tooltips/node_details.gd")
const EXTRA := {"health":"Vida máxima", "dodgeRating":"Índice de esquiva",
	"physicalMitigation":"Mitigación física", "elementalMitigation":"Mitigación elemental"}
const FLAT := ["str", "dex", "int", "vit", "armor", "resistance", "health", "dodgeRating"]

static func amount(stat: String, value: float) -> String:
	if stat in FLAT: return String.num(value, 4)
	if stat == "attacksPerSecond": return String.num(value, 4) + " ataques/s"
	return String.num(value * 100.0, 4) + " %"

static func compare(before: Dictionary, after: Dictionary) -> String:
	if not before.has("effective") or not after.has("effective"): return "Comparación no disponible."
	var lines := PackedStringArray()
	for stat in Details.Stats.merged(EXTRA):
		if not before.effective.has(stat) or not after.effective.has(stat): continue
		var a: float = before.effective[stat]
		var b: float = after.effective[stat]
		var label: String = EXTRA.get(stat, Details.Stats.get(stat, stat))
		if stat == "healthPct": label = "Bono de vida"
		if not is_equal_approx(a, b):
			lines.append("%s  %s → %s" % [label, amount(stat, a), amount(stat, b)])
		elif before.get("raw", {}).has(stat) and after.get("raw", {}).has(stat) and not is_equal_approx(before.raw[stat], after.raw[stat]):
			lines.append("%s  %s · límite alcanzado" % [label, amount(stat, b)])
	return "\n".join(lines) if not lines.is_empty() else "Sin cambios en las estadísticas efectivas."
