extends SceneTree

const Api := preload("../../loot/gems_api.gd")
const Loot := preload("../../loot/api.gd")

func same(actual: Variant,expected: Variant) -> bool:
	if expected is float or expected is int:
		if not (actual is float or actual is int): return false
		if expected==floor(expected): return actual==expected
		return absf(actual-expected)<=1e-13*absf(expected)
	if typeof(actual)!=typeof(expected): return false
	if expected is Dictionary:
		if actual.size()!=expected.size(): return false
		for k in expected:
			if not actual.has(k) or not same(actual[k],expected[k]): return false
		return true
	if expected is Array:
		if actual.size()!=expected.size(): return false
		for i in expected.size():
			if not same(actual[i],expected[i]): return false
		return true
	return actual==expected

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var file := FileAccess.open(args[0],FileAccess.READ) if args.size()==1 else null
	if not file:
		quit(2)
		return
	var counts := {}
	var failures := 0
	var rejected := 0
	while file.get_position()<file.get_length():
		var row: Dictionary = JSON.parse_string(file.get_line())
		var snapshot: Array = row.args.duplicate(true)
		var actual: Variant = Callable(Api,row.op).callv(row.args)
		var ok := false
		if row.invalid:
			rejected+=1
			ok=is_nan(actual) if row.op=="gem_healing" else actual is Dictionary and actual.is_empty()
		else:
			ok=same(actual,row.expected)
			if ok and row.op=="contributions":
				var stats := Loot.Stats.evaluate(row.args[1],row.args[2],actual.contributions)
				ok=not stats.is_empty()
			if ok and row.op=="transact":
				var wire: Dictionary = JSON.parse_string(JSON.stringify(actual.state,"",false,true))
				ok=same(Api.workshop(wire),actual.state)
		counts[row.op]=counts.get(row.op,0)+1
		if not ok or not Loot.equal_fields(row.args,snapshot):
			failures+=1
			if failures<=6: printerr(row.op," caso ",counts[row.op]," inválido ",row.invalid)
	if counts.values().reduce(func(a,b): return a+b,0)!=605 or counts.get("gem_effect")!=240 or rejected!=101: failures+=1
	print(counts," rechazos esperados ",rejected," fallos ",failures)
	quit(1 if failures else 0)
