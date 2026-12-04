extends SceneTree

const Atlas := preload("../../scripts/passives/passive_atlas.gd")
const Catalog := preload("../../scripts/passives/atlas_catalog.gd")

func exact(a: Variant,b: Variant) -> bool:
	if b is float or b is int:
		return (a is float or a is int) and a==b
	if typeof(a)!=typeof(b): return false
	if b is Dictionary:
		if a.size()!=b.size(): return false
		for key in b:
			if not a.has(key) or not exact(a[key],b[key]): return false
		return true
	if b is Array:
		if a.size()!=b.size(): return false
		for i in b.size():
			if not exact(a[i],b[i]): return false
		return true
	return a==b

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var f := FileAccess.open(args[0],FileAccess.READ) if args.size()==1 else null
	var atlas := Atlas.pilot()
	if not f or atlas==null:
		quit(2)
		return
	var counts := {}
	var failed := 0
	while f.get_position()<f.get_length():
		var row: Dictionary=JSON.parse_string(f.get_line())
		var before: Array=row.args.duplicate(true)
		var actual: Variant
		if row.op=="sequence":
			var state: Dictionary=atlas.empty("guerrero",row.args[0])
			var auth: Dictionary=row.args[1]
			for step in row.args[2]:
				var response: Dictionary=atlas.callv(step.op,[state]+step.args+[auth])
				if not exact(response,step.expected): failed+=1
				if not response.is_empty(): state=response
				state=atlas.deserialize(atlas.serialize(state,auth),auth,state.revision)
			actual=atlas.serialize(state,auth)
		elif row.op=="weighted":
			var other := Atlas.create(row.args[0])
			var auth: Dictionary=row.args[1]
			actual=other.quote(other.empty(auth.cls,auth),"hierro-3",auth)
		else: actual=atlas.callv(row.op,row.args)
		counts[row.op]=counts.get(row.op,0)+1
		if not exact(actual,row.expected) or not exact(before,row.args):
			failed+=1
			if failed<=3: printerr(row.op," ",str(actual).left(500)," esperado ",str(row.expected).left(500))
	var auth := {"cls":"paladín","characterId":"p","earned":["nivel/1"]}
	var state: Dictionary=atlas.empty("paladín",auth)
	if state.get("cls")!="paladin" or atlas.allocate(state,"egida-1",auth).is_empty(): failed+=1
	var fixture := FileAccess.get_file_as_string("res://tests/passives/profile_v3.json").strip_edges()
	var player := {"cls":"paladín","characterId":"p1","earned":["nivel/1"]}
	if fixture.is_empty() or atlas.serialize(atlas.deserialize(fixture,player,1),player)!=fixture: failed+=1
	var snap: Dictionary=atlas.snapshot()
	snap.nodes.clear()
	if atlas.snapshot().nodes.size()!=127: failed+=1
	for issue in ["self","duplicate","foreign","island","root","requirements","options","cost","limit"]:
		var d := Catalog.definition()
		match issue:
			"self": d.edges.append(["hierro-1","hierro-1"])
			"duplicate": d.edges.append([d.edges[0][1],d.edges[0][0]])
			"foreign": d.edges.append(["x","hierro-1"])
			"island": d.edges=d.edges.filter(func(e):return "raiz-monje" not in e)
			"root": d.nodes.append(d.nodes[0])
			"requirements": d.nodes[10].requirements=["hierro-7","rastreo-8"]
			"options": d.nodes[10].options=["a","a"]
			"cost": d.nodes[0].cost=1.5
			"limit": d.nodes.resize(4097)
		if Atlas.create(d)!=null: failed+=1
	if counts.get("quote")!=853 or counts.values().reduce(func(a,b):return a+b,0)!=940: failed+=1
	print(counts," fallos ",failed)
	quit(1 if failed else 0)
