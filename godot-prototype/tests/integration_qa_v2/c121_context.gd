extends "res://tests/integration_qa_v2/c120_cards.gd"
const Runtime = preload("res://scripts/integration/skill_runtime.gd")

func _run() -> void:
	for cls in ["arcanista", "paladín", "asesino"]:
		await verify_class(cls)
		for skill in Catalog.list_for_class(cls):
			var plan := Spec.compose(skill.id)
			var low := Cards.describe(plan, {}, plan.kind, 1)
			var high := Cards.describe(plan, {}, plan.kind, 70)
			check(("Faltan" in low.body) == (skill.unlockLevel > 1), skill.id)
			check("Faltan" not in high.body and low.terms == high.terms, "level " + skill.id)
			match plan.kind:
				"beam": check(String.num(Runtime.BEAM_HALF_WIDTH * 2, 2) + " m" in high.body, "actual collision width")
				"e_blink": check("llegada" in high.body, "blink")
				"shield": check("Escudo" in high.body, "shield")
				"storm": check("descargas" in high.body, "storm")
				"e_summon": check("Aliado móvil" in high.body, "summon")
				"e_meteor": check("Impacto retardado" in high.body, "meteor")
				"leap":
					var scaled: float = Runtime.level_power(70) * plan.operations[0].params.coefficient
					check(String.num(scaled, 4) in high.body and low.body != high.body, "level coefficient")
	check(cases == 1080, "coverage")
	print("C121 ", cases, " cases, errors ", failures)
	quit(int(failures > 0))
