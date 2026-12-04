extends SceneTree

const Powers := preload("../../loot/powers_api.gd")
const Sets := preload("../../loot/sets_api.gd")
const Cube := preload("../../loot/cube_api.gd")
const Loot := preload("../../loot/api.gd")

func matches(a: Variant,b: Variant) -> bool:
	if b is int or b is float:
		if not (a is int or a is float): return false
		return a==b if b==floor(b) else absf(a-b)<=1e-12*absf(b)
	if typeof(a)!=typeof(b): return false
	if b is Dictionary:
		if a.size()!=b.size(): return false
		for key in b:
			if not a.has(key) or not matches(a[key],b[key]): return false
		return true
	if b is Array:
		if a.size()!=b.size(): return false
		for i in b.size():
			if not matches(a[i],b[i]): return false
		return true
	return a==b

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var f := FileAccess.open(args[0],FileAccess.READ) if args.size()==1 else null
	if not f:
		quit(2)
		return
	var counts := {}
	var failures := 0
	while f.get_position()<f.get_length():
		var row: Dictionary = JSON.parse_string(f.get_line())
		var before: Array = row.args.duplicate(true)
		var target = Cube
		if row.op in ["unique_for","verify_unique","resolve_powers"]: target=Powers
		elif row.op in ["set_for","verify_set","resolve_gear_powers"]: target=Sets
		var actual: Variant = Callable(target,row.op).callv(row.args)
		var ok := matches(actual,row.expected) and Loot.equal_fields(before,row.args)
		if ok and row.op=="cube_transact" and not actual.is_empty():
			var restored: Dictionary = JSON.parse_string(JSON.stringify(actual,"",false,true))
			ok=matches(Cube.verify_cube(restored.cube,restored.shop,restored.economy),row.expected.cube)
		counts[row.op]=counts.get(row.op,0)+1
		if not ok:
			failures+=1
			if failures<=6: printerr(row.op," caso ",counts[row.op]," esperado ",str(row.expected).left(100)," obtenido ",str(actual).left(100))
	if counts.size()!=12 or counts.values().reduce(func(a,b):return a+b,0)!=958: failures+=1
	print(counts," fallos ",failures)
	quit(1 if failures else 0)
