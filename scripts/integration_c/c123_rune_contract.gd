extends RefCounted
## The adapter accepts catalogue documents, never new effects from external DTOs.
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")

# Read-only canonical copies bounded by the catalog, not by incoming IDs.
static var _known := {}

static func valid_pair(skill: Dictionary, rune: Dictionary = {}) -> bool:
	if not skill.get("id") is String: return false
	var id: String = skill.id
	if not _known.has(id):
		var original := Catalog.get_skill(id)
		if original.is_empty() or original.id != id: return false
		_known[id] = {"skill":original, "runes":{}}
	var ref_data: Dictionary = _known[id]
	if skill != ref_data.skill: return false
	if rune.is_empty(): return true
	if rune.get("skillId") != id: return false
	var index: Variant = rune.get("index")
	if not (index is int or index is float) or not is_finite(index) or index < 0 or index > 4 or floor(index) != index:
		return false
	var key := int(index)
	if not ref_data.runes.has(key):
		var original := Catalog.get_rune(id, key)
		if original.is_empty() or original.skillId != id or original.index != key: return false
		ref_data.runes[key] = original
	return rune == ref_data.runes[key]

# Numeric-only rune family. Both arguments come from ExecutionSpec, not a save.
static func change(base: Dictionary, plan: Dictionary, pixels_per_metre: float) -> String:
	var rune: Dictionary = plan.rune
	if rune.is_empty() or not rune.behavior.is_empty() or not rune.element.is_empty(): return ""
	var fields: Dictionary = rune.modifiers
	var a: Dictionary = base.legacyParams
	var b: Dictionary = plan.legacyParams
	var lines := PackedStringArray()
	if fields.has("m"):
		lines.append("Coeficiente ×%s → ×%s" % [String.num(a.m,4), String.num(b.m,4)])
	if fields.has("pierce") and a.get("pierce",0):
		lines.append("Ya perfora sin runa.")
	if fields.has("r") and pixels_per_metre > 0:
		lines.append("Radio %s → %s m" % [String.num(a.r / pixels_per_metre,2), String.num(b.r / pixels_per_metre,2)])
	if fields.has("inv"):
		lines.append("Invulnerabilidad %s → %s s" % [String.num(a.get("inv",0),2), String.num(b.inv,2)])
	if fields.has("dur"):
		var info: Dictionary = plan.operations[0].params
		if info.get("adaptation") == "heal_over_time_same_total":
			lines.append("Misma curación total en %d pulsos durante %s s." % [info.ticks, String.num(info.durationMs / 1000.0, 3)])
		else:
			lines.append("Duración %s → %s s" % [String.num(a.dur,3), String.num(b.dur,3)])
	if fields.has("pw"):
		lines.append("Factor de potencia ×%s" % String.num(plan.powerScale,3))
	return "\n".join(lines)
