extends SceneTree

const Api := preload("../../loot/api.gd")
var failures := 0
var samples := 0
var imported := 0
var roundtrips := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures+=1
		if failures<=10: printerr("Caso ",samples," · ",label)

func matches(a: Variant,b: Variant) -> bool:
	if b is float or b is int:
		if not (a is int or a is float): return false
		if b==floor(b): return a==b
		return absf(a-b)<=1e-13*absf(b)
	if typeof(a)!=typeof(b): return false
	if b is Dictionary:
		if a.size()!=b.size(): return false
		for k in b:
			if not a.has(k) or not matches(a[k],b[k]): return false
		return true
	if b is Array:
		if a.size()!=b.size(): return false
		for i in b.size():
			if not matches(a[i],b[i]): return false
		return true
	return a==b

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()!=1:
		quit(2)
		return
	var f := FileAccess.open(args[0],FileAccess.READ)
	if not f:
		quit(2)
		return
	var catalog: Array = JSON.parse_string(f.get_line())
	check(matches(Api.base_catalog(),catalog),"catálogo")
	var copy := Api.base_catalog()
	copy[0].classes.clear()
	check(matches(Api.base_catalog(),catalog),"copia independiente")
	var qualities := {}
	var slots_seen := {}
	var sockets_seen := {}
	var rarities := {}
	while f.get_position()<f.get_length():
		var row: Dictionary = JSON.parse_string(f.get_line())
		var item := Api.generate(row.context,int(row.seed),int(row.ordinal))
		samples+=1
		check(not item.is_empty(),"generar")
		if item.is_empty(): continue
		var expected: Dictionary = row.item
		expected.allocation={}
		for a in expected.affixes: expected.allocation[a.stat]=a.points
		check(matches(item,expected),"objeto completo")
		check(matches(Api.rarity_probabilities(row.context),row.probabilities),"probabilidades")
		check(Api.verify_generated(item),"regeneración")
		if Api.verify_generated(expected): imported+=1
		if Api.verify_generated(JSON.parse_string(JSON.stringify(item,"",false,true))): roundtrips+=1
		check(item.spent<=item.budget+1e-10,"presupuesto")
		qualities[item.quality]=true
		slots_seen[item.baseId]=true
		sockets_seen[item.naturalSockets]=true
		rarities[item.rarity]=true
		var base: Dictionary = catalog.filter(func(b):return b.id==expected.baseId)[0]
		for cls in catalog.back().classes:
			check(Api.can_equip(item,cls,70)==(cls in base.classes),"clase")
		check(not Api.can_equip(item,row.context.cls,int(item.requiredLevel)-1),"nivel")
		if samples==1:
			for field in item:
				var bad := item.duplicate(true)
				bad.erase(field)
				check(not Api.verify_generated(bad),"falta "+field)
			for field in ["seed","ordinal"]:
				var bad := item.duplicate(true)
				bad.origin[field]=0.5
				check(not Api.verify_generated(bad),"contador fraccionario")
			for invalid in [{"playerLevel":71},{"encounterId":"🚪".repeat(65)},{"source":"demo"},{"cls":"otra"},{"highestRift":-1},{"difficultyIndex":4,"unlockedTorment":0}]:
				var context: Dictionary = row.context.merged(invalid,true)
				check(Api.generate(context,42).is_empty() and Api.rarity_probabilities(context).is_empty(),"contexto inválido")
			check(Api.generate(row.context,-1).is_empty() and Api.generate(row.context,42,4294967296).is_empty(),"uint32")
		if item.affixes.size()>0:
			item.affixes[0].value+=0.00001
			check(not Api.verify_generated(item),"afijo adulterado")
	check(samples>=1356 and qualities.size()==3 and slots_seen.size()==17 and sockets_seen.size()==4 and rarities.size()==5,"cobertura")
	check(imported==samples and roundtrips==samples,"serialización")
	print("Importaciones JS exactas ",imported,", JSON Godot exactos ",roundtrips)
	print("Objetos ",samples,", calidades ",qualities.keys(),", fallos ",failures)
	quit(1 if failures else 0)
