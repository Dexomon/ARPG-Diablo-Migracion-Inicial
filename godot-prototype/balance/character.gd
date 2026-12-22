extends RefCounted

const C := preload("curves.gd")
const Combat := preload("combat.gd")
const MAIN := {"guerrero":"str","cazador":"dex","arcanista":"int","paladín":"str","asesino":"dex","nigromante":"int","monje":"dex"}
const LIMIT := {"critChance":0.6,"critExtra":2.,"attacksPerSecond":3.,"reduction":0.25,"block":0.30,"dodge":0.25,"cooldown":0.40,"resourceCost":0.35}
const BRANCH := {"ofensiva":"additive","defensiva":"healthPct","utilidad":"resourceGeneration","dominio":"skillDamage"}

# Perfil calibrado 007C2. Las fuentes externas ya están expresadas en unidades de estadística.
static func evaluate(cls: String, level: Variant, modifiers: Array = [], paragon: Dictionary = {}, base_aps: float = 1.0) -> Dictionary:
	if not MAIN.has(cls) or not C.integer(level,1,70) or not C.amount(base_aps,3) or base_aps < 0.5: return {}
	var raw := {"health":90. + 4 * (level-1), "weapon":0., "flat":0., "armor":0., "resistance":0.,
		"additive":0., "dodgeRating":0., "healthPct":0., "skillDamage":0., "resourceGeneration":0.}
	for stat in LIMIT: raw[stat] = 0.
	raw.critChance = 0.05
	raw.critExtra = 0.5
	raw.attacksPerSecond = base_aps
	var ids := {}
	for stat in ["str","dex","int","vit"]:
		raw[stat] = 15 + 2*(level-1) if MAIN[cls] == stat else 9 + level
		ids["innato/"+cls+"/"+stat] = true
	for stat in ["health","attacksPerSecond","critExtra","critChance"]: ids["base/"+cls+"/"+stat] = true
	for key in ["atributo/str/armor","atributo/dex/dodgeRating","atributo/int/resistance","atributo/vit/health","índice/dodgeRating/dodge","calibration/innate/health","atributo/"+MAIN[cls]+"/additive"]: ids[key] = true
	for branch in paragon:
		if not BRANCH.has(branch): return {}
		var bonus := C.bonus(branch,paragon[branch])
		if not is_finite(bonus): return {}
		raw[BRANCH[branch]] += bonus
		ids["paragon/"+branch+"/"+BRANCH[branch]] = true
	for mod in modifiers:
		if not mod is Dictionary: return {}
		for key in ["id","category","source","stat"]:
			if not mod.get(key) is String or mod[key].strip_edges().is_empty(): return {}
		if ids.has(mod.id) or not raw.has(mod.stat) or not C.amount(mod.get("value")): return {}
		ids[mod.id] = true
		raw[mod.stat] = float(raw[mod.stat]) + mod.value
	raw.health += 0.30 * (C.reference_power(level).health - 130) + 4 * raw.vit
	raw.armor += raw.str
	raw.resistance += raw.int / 2.0
	raw.dodgeRating += raw.dex
	raw.additive += 0.0025 * raw[MAIN[cls]]
	var k := Combat.constant_k(level)
	raw.dodge += raw.dodgeRating / (raw.dodgeRating + 4*k)
	raw.physicalMitigation = raw.armor / (raw.armor+k)
	raw.elementalMitigation = raw.resistance / (raw.resistance+k)
	var effective := raw.duplicate()
	for stat in LIMIT: effective[stat] = minf(raw[stat],LIMIT[stat])
	effective.physicalMitigation = minf(0.6,raw.physicalMitigation)
	effective.elementalMitigation = minf(0.5,raw.elementalMitigation)
	effective.health *= 1 + raw.healthPct
	for key in raw:
		if not C.amount(raw[key]) or not C.amount(effective[key]): return {}
	return {"raw":raw,"effective":effective}
