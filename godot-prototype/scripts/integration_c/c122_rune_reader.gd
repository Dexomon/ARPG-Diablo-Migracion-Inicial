extends RefCounted
## Read-only comparison for touch, mouse and keyboard. No access to the loadout.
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
			var description: String = rune.description
			if plan.kind == "buff" and plan.fx.has("summon") and rune.modifiers.has("dur"):
				description += " de la mejora personal. Los aliados conservan su duración."
			var numeric := RuneContract.change(base, plan, Runtime.PIXELS_PER_METER)
			if plan.operations[0].params.get("adaptation") != "heal_over_time_same_total":
				entry += "\n" + description
			if not numeric.is_empty(): entry += "\n" + numeric
		sections.append(entry)
	return "\n\n".join(sections)
