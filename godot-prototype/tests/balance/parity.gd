extends SceneTree

const C := preload("../../balance/curves.gd")
const E := preload("../../balance/encounter.gd")
const A := preload("../../balance/combat.gd")
const Rotation := preload("../../balance/rotation.gd")
const Power := preload("../../balance/power.gd")
const Stats := preload("../../balance/character.gd")

func same(a: Variant,b: Variant, exact: bool) -> bool:
	if b is Dictionary:
		if not a is Dictionary or a.size()!=b.size(): return false
		for k in b:
			if not a.has(k) or not same(a[k],b[k],exact): return false
		return true
	if b is float or b is int:
		return C.amount(a) and (a==b if exact else absf(a-b)<=1e-12*maxf(1,absf(b)))
	return a==b

func _initialize() -> void:
	var file := FileAccess.open("res://tests/balance/oracle.jsonl",FileAccess.READ)
	var groups := {}
	var failed := 0
	if not file:
		quit(1)
		return
	while file.get_position()<file.get_length():
		var row = JSON.parse_string(file.get_line())
		if not row is Dictionary:
			failed+=1
			continue
		var api = C
		if row.op in ["enemy","reward","ttk"]: api=E
		if row.op in ["attack","defense"]: api=A
		if row.op in ["piece_budget","base_stats"]: api=Power
		if row.op=="simulate": api=Rotation
		if row.op=="evaluate": api=Stats
		var actual = Callable(api,row.op).callv(row.args)
		groups[row.op]=groups.get(row.op,0)+1
		if not same(actual,row.expected,row.op in ["level_xp","paragon_xp"]):
			failed+=1
			if failed<=5: print("Discrepancia ",row)
	for bad in [-1,NAN,INF,1.5,9007199254740992]:
		if not is_nan(C.paragon_xp(bad)): failed+=1
	if not A.attack({"weapon":1,"critChance":0.61}).is_empty(): failed+=1
	if not A.defense({"level":1,"health":1}).is_empty(): failed+=1
	if groups.is_empty(): failed+=1
	print("Casos por operación ",groups,"; discrepancias ",failed)
	quit(1 if failed else 0)
