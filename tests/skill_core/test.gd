extends SceneTree
const C = preload("../../scripts/skill_core/skill_catalog.gd")
const L = preload("../../scripts/skill_core/skill_loadout.gd")
const R = preload("../../scripts/skill_core/skill_rules.gd")
var failures := 0
func check(ok: bool) -> void:
	if not ok:
		failures += 1
		push_error(str(get_stack()))
func _initialize() -> void:
	var oracle: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://scripts/skill_core/catalog.json"))
	for cls in oracle:
		var a := {"cls":cls,"characterId":"demo","level":70}
		var s := L.empty("demo",cls)
		var ctx := {"resource":100,"cooldownRemaining":0,"costReduction":1,"cooldownReduction":1}
		check(C.resource(cls) == oracle[cls].resource)
		for entry in oracle[cls].skills:
			var k: Dictionary = entry.skill
			check(C.get_skill(k.id) == k)
			var next := L.assign(s,0,k.id,a)
			check(L.validate(next,a) and next.slots[0] == k.id and s.revision == 0)
			for j in 5:
				check(C.get_rune(k.id,j) == entry.runes[j])
				var selected := L.select_rune(next,k.id,j,a)
				var q := R.quote_cast(selected,0,a,ctx)
				check(q.allowed and q.cost == floori(k.cost*entry.runes[j].modifiers.get("cost",1)*0.5+0.5) and is_equal_approx(q.cooldownSeconds,k.cooldownSeconds*entry.runes[j].modifiers.get("cd",1)*0.25))
		a.level = 1
		check(R.quote_cast(s,1,a,ctx).reason == "locked" and L.assign(s,0,s.slots[1],a).is_empty())
		ctx.resource = 0
		check(R.quote_cast(s,0,a,ctx).reason == "resource")
		ctx.cooldownRemaining = 1
		check(R.quote_cast(s,0,a,ctx).reason == "cooldown")
		for bad in [null,-1,NAN,INF,"1",true]:
			ctx.costReduction = bad
			check(R.quote_cast(s,0,a,ctx).reason == "invalid")
	print("skill_core failures=", failures)
	quit(int(failures != 0))
