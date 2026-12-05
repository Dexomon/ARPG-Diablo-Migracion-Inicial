extends SceneTree
const Cat := preload("res://scripts/exploration_core/exploration_catalog.gd")
const Rules := preload("res://scripts/exploration_core/travel_rules.gd")
const Recipes := preload("res://scripts/exploration_core/recipes.gd")
const World := preload("res://scripts/world_core/world_catalog.gd")
const Travel := preload("res://scripts/world_core/world_travel.gd")
const Interiors := preload("res://scripts/interior_core/interior_catalog.gd")
const Services := preload("res://scripts/interior_core/service_catalog.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL ",label)

func authority(s: Dictionary) -> Dictionary:
	return {"characterId":s.characterId,"activeCharacterId":s.characterId,"currentZone":s.currentZone,
		"revision":s.revision,"level":20,"actorAlive":true,"paused":false,"mounted":false,"atGateId":"","waypoints":[]}

func ask(s: Dictionary, a: Dictionary, kind: String, to: String) -> Dictionary:
	var req := {"kind":kind,"to":to}
	var before_s := s.duplicate(true)
	var before_a := a.duplicate(true)
	var before_r := req.duplicate(true)
	var q := Rules.quote(s,req,a)
	check(q.size() == 5 and typeof(q.allowed) == TYPE_BOOL and typeof(q.requirements) == TYPE_DICTIONARY,"travel shape")
	check(q == Rules.quote(s,req,a),"travel determinism")
	var same_authority := a == before_a
	# NaN != NaN; validar su preservación explícitamente antes de comparar el resto.
	if typeof(before_a.get("level")) == TYPE_FLOAT and is_nan(before_a.level):
		var comparable := a.duplicate(true)
		same_authority = typeof(comparable.get("level")) == TYPE_FLOAT and is_nan(comparable.level)
		comparable.erase("level")
		before_a.erase("level")
		same_authority = same_authority and comparable == before_a
	check(s == before_s and same_authority and req == before_r,"travel purity")
	return q

func move(t: RefCounted, to: String) -> void:
	var quote: Dictionary = t.quote_travel(to,"gate","step-"+str(t.snapshot().revision))
	check(not quote.is_empty() and t.commit_travel(quote),"world setup "+to)

func visit_all(t: RefCounted, visited: Dictionary) -> void:
	var from: String = t.snapshot().currentZone
	visited[from] = true
	for to in World.list_neighbors(from):
		if not visited.has(to):
			move(t,to)
			visit_all(t,visited)
			move(t,from)

func _initialize() -> void:
	var features := Cat.list_features()
	check(features.size() == 7,"feature count")
	var ids := {}
	for row in features:
		check(row.size() == 6 and not ids.has(row.id) and row.source.begins_with("js/main.js:"),"feature shape")
		ids[row.id] = true
		check(Cat.get_feature(row.id) == row,"feature lookup")
		row.legacyParams.clear()
		row.requirements.clear()
		check(not Cat.get_feature(row.id).legacyParams.is_empty(),"feature copy")
	check(Cat.get_feature("unknown").is_empty(),"unknown feature")
	check(Cat.get_feature("mount").requirements.minLevel == 20,"mount legacy")
	var species: Array = Cat.get_feature("fishing").legacyParams.species
	var total := 0.0
	for fish in species:
		total += fish.weight
	check(species.size() == 6 and total == 100.0,"fish weights")
	species[0].weight = -1
	check(Cat.get_feature("fishing").legacyParams.species[0].weight == 46,"nested copy")
	check(Cat.get_feature("archipelago").legacyParams.islandNames.size() == 10,"island names")
	check(Cat.get_feature("archipelago").legacyParams.islandMissions.size() == 4,"island missions")
	check(Cat.get_feature("boat").legacyParams.descriptive_only,"boat no execution")
	var t := Travel.new()
	check(t.configure("hero-23"),"configure")
	var s := t.snapshot()
	var a := authority(s)
	check(ask(s,a,"gate","f0").reason == "gate_contact_required","gate contact")
	a.atGateId = "gate/town/f0"
	check(ask(s,a,"gate","f0").allowed,"gate quote")
	check(not ask(s,a,"gate","f1").allowed,"wrong gate")
	check(not ask(s,a,"gate","c0").allowed,"no shortcut")
	check(not ask(s,a,"waypoint","f0").allowed,"undiscovered")
	check(not ask(s,a,"boat","w0").allowed and ask(s,a,"archipelago","w1").reason == "descriptive_only","maritime denied")
	check(not ask(s,a,"unknown","town").allowed,"unknown action")
	for level in range(1,71):
		a.level = level
		check(ask(s,a,"mount","town").allowed == (level >= 20),"mount level "+str(level))
	a.level = 20
	check(not ask(s,a,"mount","f0").allowed,"mount same zone")
	a.mounted = true
	check(not ask(s,a,"mount","town").allowed and ask(s,a,"dismount","town").allowed,"mount toggle")
	a.level = 1
	check(ask(s,a,"dismount","town").allowed,"safe release below unlock")
	a.mounted = false
	check(not ask(s,a,"dismount","town").allowed,"no repeated dismount")
	for invalid in [0,71,-1,20.0,true,"20",NAN,INF]:
		a.level = invalid
		check(not ask(s,a,"mount","town").allowed,"invalid level")
	a = authority(s)
	for key in a.keys():
		var bad := a.duplicate(true)
		bad.erase(key)
		check(not ask(s,bad,"mount","town").allowed,"missing authority "+key)
	for pair in [["activeCharacterId","other"],["currentZone","f0"],["revision",1],
			["characterId","other"],["actorAlive",false],["paused",true],["atGateId","gate/f0/town"],
			["waypoints",["f0"]],["mounted",1]]:
		var bad := a.duplicate(true)
		bad[pair[0]] = pair[1]
		check(not ask(s,bad,"mount","town").allowed,"bad authority "+pair[0])
	var forged := s.duplicate(true)
	forged.discovered = ["town","c0"]
	check(not ask(forged,a,"mount","town").allowed,"forged state")
	forged = s.duplicate(true)
	forged.revision = 0.0
	check(not ask(forged,a,"mount","town").allowed,"strict state int")
	var visited := {}
	visit_all(t,visited)
	check(visited.size() == 40 and t.snapshot().currentZone == "town","world all zones")
	# Probar las 86 puertas dirigidas y 40 x 40 destinos usando estados de WorldTravel.
	var all_states := {}
	collect_states(t,all_states)
	check(all_states.size() == 40,"all snapshots")
	for from in all_states:
		s = all_states[from]
		a = authority(s)
		a.waypoints = ["f0","f1","f2","f3","f4"]
		for zone in World.list_zones():
			var to: String = zone.id
			var gate := World.get_gate(from,to)
			a.atGateId = gate.get("id","")
			check(ask(s,a,"gate",to).allowed == not gate.is_empty(),"gate "+from+" -> "+to)
			var from_kind: String = World.get_zone(from).kind
			var expected: bool = from != to and from_kind in ["hub","field","interior"] and zone.kind in ["hub","field"]
			check(ask(s,a,"waypoint",to).allowed == expected,"waypoint "+from+" -> "+to)
	a = authority(all_states.town)
	check(ask(all_states.town,a,"waypoint","f0").reason == "waypoint_not_activated","activation")
	for invalid in [["f0","f0"],["c0"],["f5"],[1],{}]:
		a.waypoints = invalid
		check(not ask(all_states.town,a,"waypoint","f0").allowed,"invalid activation")
	check_recipe()
	print("GODOT-023B: ",checks-failures,"/",checks," checks")
	quit(0 if failures == 0 else 1)

func collect_states(t: RefCounted, out: Dictionary) -> void:
	var s: Dictionary = t.snapshot()
	out[s.currentZone] = s
	for to in World.list_neighbors(s.currentZone):
		if not out.has(to):
			move(t,to)
			collect_states(t,out)
			move(t,s.currentZone)

func check_recipe() -> void:
	var rows := Recipes.list_recipes()
	check(rows.size() == 5,"recipe count")
	var ids := {}
	check(Interiors.get_interior("i2").worldService == "guild","guild location")
	check(Services.get_service("cocinero-fish").npcId == "cocinero","service ref")
	for row in rows:
		check(row.size() == 6 and not ids.has(row.id) and row.output.descriptive_only,"recipe shape")
		ids[row.id] = true
		var ingredient: Dictionary = row.ingredients[0]
		var a := {"characterId":"hero-23","activeCharacterId":"hero-23","zoneId":"i2",
			"npcId":"cocinero","actorAlive":true,"level":1,"stock":{ingredient.id:ingredient.count}}
		var before := a.duplicate(true)
		var q := Recipes.quote(row.id,a)
		check(q.size() == 4 and q.allowed and q.reason == "ok","recipe allowed")
		check(q.ingredients == row.ingredients and q.output == row.output,"canonical recipe")
		check(q == Recipes.quote(row.id,a) and before == a,"recipe deterministic and pure")
		q.ingredients[0].count = 999
		q.output.legacyEffects[0].v = -1
		check(Recipes.quote(row.id,a).ingredients == row.ingredients and Recipes.quote(row.id,a).output == row.output,"copy")
		for count in [0,ingredient.count-1,-1,1.0,1000001,true,"3",INF,[1]]:
			a.stock[ingredient.id] = count
			check(not Recipes.quote(row.id,a).allowed,"bad or missing stock")
		a = before.duplicate(true)
		a.stock = {}
		check(not Recipes.quote(row.id,a).allowed,"absent stock")
		for pair in [["zoneId","town"],["npcId","other"],["characterId","other"],["activeCharacterId","other"],
				["actorAlive",false],["actorAlive",1],["level",0],["level",71],["level",1.0],["level",true],
				["stock",{"unknown":5}],["stock",[]],["stock",{"Sardina":-1}]]:
			var bad := before.duplicate(true)
			bad[pair[0]] = pair[1]
			check(not Recipes.quote(row.id,bad).allowed,"invalid recipe authority "+pair[0])
		for key in before.keys():
			var bad := before.duplicate(true)
			bad.erase(key)
			check(not Recipes.quote(row.id,bad).allowed,"recipe missing "+key)
		row.output.legacyEffects.clear()
		check(not Recipes.quote(row.id,before).output.legacyEffects.is_empty(),"list copy")
	check(not Recipes.quote("unknown",{}).allowed and Recipes.quote("unknown",{}).output.is_empty(),"unknown recipe")
