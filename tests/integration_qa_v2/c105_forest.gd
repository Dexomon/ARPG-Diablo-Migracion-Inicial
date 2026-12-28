extends SceneTree
const Forest = preload("res://scripts/integration_c/c105_forest.gd")
const View = preload("res://scripts/integration_c/c105_view.gd")
const Combat = preload("res://scripts/integration/combat_bridge.gd")
var errors := 0
var checks := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		push_error(message)

func _initialize() -> void:
	var battle := Combat.new()
	var id := Forest.PILOT
	check(Forest.prepare(id,1,1,0,"closed",battle).is_empty(),"unavailable Balance")
	if not battle.enable():
		push_error("Assembled Balance required")
		quit(1)
		return
	for i in 30:
		var seed := 4294967295 if i==29 else i
		var level := 1 if i%2==0 else 70
		var diff := i%4
		var key := "qa-%d"%seed
		var prepared := Forest.prepare(id,seed,level,diff,key,battle)
		check(not prepared.is_empty(),key)
		if prepared.is_empty(): continue
		var plan: Dictionary = prepared.plan
		var expected := Forest.Bridge.prepare("crypt",seed,level,diff,key,battle)
		check(prepared.run.snapshot()==expected.run.snapshot() and expected.profiles==prepared.profiles,"canonical Balance")
		var view := View.new()
		check(not view.configure(plan.layout),"never relabel a variant")
		check(view.configure_forest(plan,seed,level,diff),"actual projection")
		check(not view.configure_forest(plan,seed,level,diff),"single use")
		var entry := Vector2i(plan.layout.entrance.x,plan.layout.entrance.y)
		for s in plan.layout.spawns:
			check(view.distance_tiles(Vector2i(s.x,s.y),entry)>0 and prepared.profiles.has(s.id),"reachable encounter")
		var corrupt := plan.duplicate(true)
		corrupt.objective.kind = "relic"
		check(not Forest.validate(corrupt,id,seed,level,diff),"unsupported objective")
		corrupt = plan.duplicate(true)
		corrupt.layout.version = expected.layout.version
		check(not Forest.validate(corrupt,id,seed,level,diff),"false version")
		corrupt = plan.duplicate(true)
		corrupt.layout.spawns[0].x = entry.x
		corrupt.layout.spawns[0].y = entry.y
		check(not Forest.validate(corrupt,id,seed,level,diff),"collision")
		corrupt = plan.duplicate(true)
		corrupt.layout.seed = float(seed)
		check(not Forest.validate(corrupt,id,seed,level,diff),"float seed")
		plan.layout.tiles.clear()
		check(not view.map_snapshot().tiles.is_empty(),"owned geometry")
		view.free()
	check(Forest.preview("dungeon-variant/0/caverns",42,70,0).is_empty(),"relic blocked")
	check(Forest.preview(id,0,0,0).is_empty() and Forest.preview(id,-1,1,0).is_empty(),"bounds")
	check(Forest.prepare(id,0,1,0,"",battle).is_empty(),"run id")
	print("105C ",checks," checks / ",errors," failures")
	quit(1 if errors else 0)
