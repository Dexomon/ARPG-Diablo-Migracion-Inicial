extends SceneTree
const Spec = preload("res://scripts/skill_execution_core/execution_spec.gd")
const Catalog = preload("res://scripts/skill_core/skill_catalog.gd")
const Loadout = preload("res://scripts/skill_core/skill_loadout.gd")
const Rules = preload("res://scripts/skill_core/skill_rules.gd")
const Contract = preload("res://scripts/integration_c/c123_rune_contract.gd")
var failures := 0
var checks := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures <= 8: push_error(label)

func _case(row: PackedStringArray) -> void:
	var task := row[1]
	var id := row[2]
	var idx := row[3].to_int()
	var level := row[4].to_int()
	var skill := Catalog.get_skill(id)
	var rune := Catalog.get_rune(id, idx)
	check(rune.name == row[5] and rune.modifiers == JSON.parse_string(row[6]), task + " matrix")
	check(Contract.valid_pair(skill, rune) and Spec.supports(skill, rune), task + " canonical")
	var other := Catalog.get_rune("monje/0" if skill.cls != "monje" else "guerrero/0", idx)
	check(not Spec.supports(skill, other), task + " foreign")
	for key in rune:
		var missing := rune.duplicate(true)
		missing.erase(key)
		check(not Spec.supports(skill, missing), task + " missing " + key)
	for bad in [idx + .5, -1, 5, "0", true, INF, NAN]:
		var changed := rune.duplicate(true)
		changed.index = bad
		check(not Spec.supports(skill, changed), task + " index")
	var forged := rune.duplicate(true)
	forged.modifiers.cost = -1
	check(not Spec.supports(skill, forged), task + " cost")
	forged = rune.duplicate(true)
	forged.description += "!"
	check(not Spec.supports(skill, forged), task + " description")
	var altered := skill.duplicate(true)
	altered.cost += 1
	check(not Spec.supports(altered, rune) and Spec.supports(skill, rune), task + " cache")
	var a := {"cls":skill.cls, "level":level - 1, "characterId":"qa/123"}
	var state := Loadout.empty(a.characterId, skill.cls)
	check(Loadout.select_rune(state,id,idx,a).is_empty(), task + " locked")
	a.level = level
	state = Loadout.assign(state, 0, id, a)
	var chosen := Loadout.select_rune(state, id, idx, a)
	check(not chosen.is_empty() and state.runes.is_empty(), task + " select")
	if chosen.is_empty(): return
	var ctx := {"resource":row[8].to_int(), "cooldownRemaining":0.0, "costReduction":0.0, "cooldownReduction":0.0}
	var q := Rules.quote_cast(chosen, 0, a, ctx)
	check(q.allowed and q.cost == row[8].to_int() and is_equal_approx(q.cooldownSeconds,row[10].to_float()), task + " terms")
	ctx.cooldownRemaining = q.cooldownSeconds
	check(not Rules.quote_cast(chosen,0,a,ctx).allowed, task + " cooldown")
	ctx.cooldownRemaining = 0.0
	ctx.resource -= 1
	check(not Rules.quote_cast(chosen,0,a,ctx).allowed, task + " resource")
	var base := Spec.compose(id)
	var plan := Spec.compose(id,idx)
	for key in rune.modifiers:
		var scale: float = rune.modifiers[key]
		match key:
			"pw": check(is_equal_approx(plan.powerScale, scale),task + " power")
			"inv": check(is_equal_approx(plan.legacyParams.inv, base.legacyParams.get("inv",0.0) + scale),task + " immunity")
			"pierce": check(plan.operations[0].params.pierce,task + " pierce")
			"m","r","dur":
				if key == "dur" and plan.kind == "heal":
					check(plan.operations[0].params.durationMs == roundi(1000*scale),task + " heal")
				else:
					check(is_equal_approx(plan.legacyParams[key],base.legacyParams[key]*scale),task + " numeric")
	check(Loadout.select_rune(chosen,id,-1,a).runes.is_empty(),task + " clear")

func _initialize() -> void:
	var file := FileAccess.open("res://tests/integration_qa_v2/c123_runes.csv.txt",FileAccess.READ)
	if file == null:
		push_error("Missing rune matrix")
		quit(1)
		return
	file.get_csv_line()
	var batches := [0,0,0,0]
	while file.get_position() < file.get_length():
		var row := file.get_csv_line()
		if row.size() != 11:
			check(false,"row shape")
			continue
		batches[row[0].to_int() - 1] += 1
		_case(row)
	file.close()
	check(batches == [50,50,50,7], "coverage")
	print("C123 ", checks - failures, "/", checks, " batches ", batches)
	quit(int(failures > 0))
