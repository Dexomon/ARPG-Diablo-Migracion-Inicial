extends RefCounted
## Read-only comparison for touch, mouse and keyboard. No access to the loadout.
const Recharge = preload("res://scripts/integration_c/c124_recharge.gd")
const RuneContract = preload("res://scripts/integration_c/c123_rune_contract.gd")
const Runtime = preload("res://scripts/integration/skill_runtime.gd")
const Spec = preload("res://scripts/skill_execution_core/execution_spec.gd")
const Rules = preload("res://scripts/skill_core/skill_rules.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")

static func compare(id: String, selected: int, level: int, stats: Dictionary) -> String:
	var skill := Catalog.get_skill(id)
	if skill.is_empty(): return ""
	var resource: String = Catalog.resource(skill.cls).name
	var sections := PackedStringArray()
	var base := Spec.compose(id)
	for index in range(-1, 5):
		var plan := base if index < 0 else Spec.compose(id, index)
		if plan.is_empty(): continue
		var rune: Dictionary = plan.rune
		var terms := Rules.cast_terms(skill, rune, stats.get("resourceCost", 0.0), stats.get("cooldown", 0.0))
		if terms.is_empty(): continue
		var title: String = rune.get("name", "Sin runa")
		var unlock := maxi(skill.unlockLevel, rune.get("unlockLevel", 1))
		if index == selected: title += " · actual"
		if level < unlock: title += " · requiere nivel %d" % unlock
		if plan.status != "ready_for_adapter": title += " · pendiente"
		var entry := "%s\n%d %s · %s s" % [title, terms.cost, resource, String.num(terms.cooldownSeconds, 4)]
		if index >= 0:
			entry += "\n" + describe(base, plan, stats)
		sections.append(entry)
	return "\n\n".join(sections)

# Keep the active card, comparison and hover text on the same execution plan.
static func describe(base: Dictionary, plan: Dictionary, stats: Dictionary) -> String:
	if plan.is_empty() or plan.rune.is_empty(): return ""
	var rune: Dictionary = plan.rune
	var description: String = rune.description
	if not rune.behavior.is_empty() or not rune.element.is_empty(): return description
	var lines := PackedStringArray()
	if plan.fx.has("summon") and rune.modifiers.has("dur") and plan.kind == "buff":
		lines.append("Cambia la mejora personal. Los aliados conservan su duración.")
	var cr: float = stats.get("resourceCost", 0.0)
	var cd: float = stats.get("cooldown", 0.0)
	var delta := Recharge.change(Rules.cast_terms(plan.skill, {}, cr, cd),
		Rules.cast_terms(plan.skill, rune, cr, cd), Catalog.resource(plan.skill.cls).name)
	if not delta.is_empty(): lines.append(delta)
	var numeric := RuneContract.change(base, plan, Runtime.PIXELS_PER_METER)
	if rune.modifiers.has("pierce") and not base.legacyParams.get("pierce", 0):
		lines.append("El proyectil atraviesa enemigos.")
	if plan.kind == "contagio" and rune.modifiers.has("pw"):
		numeric = "El factor de potencia no modifica el contagio."
	if not numeric.is_empty(): lines.append(numeric)
	return description if lines.is_empty() else "\n".join(lines)
