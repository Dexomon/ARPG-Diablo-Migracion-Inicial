extends RefCounted

const Loadout = preload("skill_loadout.gd")
const Catalog = preload("skill_catalog.gd")

static func quote_cast(state: Dictionary, slot: int, authority: Dictionary, context: Dictionary) -> Dictionary:
	var quote := {"skillId":"","allowed":false,"reason":"invalid","cost":0,"cooldownSeconds":0.0,"runeIndex":-1,"effectSpec":{}}
	if not Loadout.validate(state, authority) or slot < 0 or slot >= 6:
		return quote
	for key in ["resource","cooldownRemaining","costReduction","cooldownReduction"]:
		var v: Variant = context.get(key)
		if not (v is int or v is float) or not is_finite(v) or v < 0 or (key.ends_with("Reduction") and v > 1):
			return quote
	var skill := Catalog.get_skill(state.slots[slot])
	var i: int = state.runes.get(skill.id,-1)
	var rune := Catalog.get_rune(skill.id,i)
	var terms := cast_terms(skill, rune, context.costReduction, context.cooldownReduction)
	if terms.is_empty(): return quote
	quote.skillId = skill.id
	quote.runeIndex = i
	quote.cost = terms.cost
	quote.cooldownSeconds = terms.cooldownSeconds
	quote.effectSpec = {"skill":skill,"rune":rune}
	if authority.level < skill.unlockLevel:
		quote.reason = "locked"
	elif context.cooldownRemaining > 0:
		quote.reason = "cooldown"
	elif context.resource < quote.cost:
		quote.reason = "resource"
	else:
		quote.reason = "ok"
		quote.allowed = true
	return quote

# Shared with the book for locked and unequipped skills. Does not authorize a cast.
static func cast_terms(skill: Dictionary, rune: Dictionary, cost_reduction: float, cooldown_reduction: float) -> Dictionary:
	if skill.is_empty() or (not rune.is_empty() and rune.get("skillId") != skill.id): return {}
	if not is_finite(cost_reduction) or not is_finite(cooldown_reduction): return {}
	if cost_reduction < 0 or cost_reduction > 1 or cooldown_reduction < 0 or cooldown_reduction > 1: return {}
	var mods: Dictionary = rune.get("modifiers",{})
	return {
		"cost":floori(skill.cost * mods.get("cost",1.0) * (1.0 - minf(0.5,cost_reduction)) + 0.5),
		"cooldownSeconds":skill.cooldownSeconds * mods.get("cd",1.0) * (1.0 - minf(0.75,cooldown_reduction))
	}
