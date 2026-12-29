extends SceneTree
## Real enemies and real DungeonRun on isolated nodes. Damage is injected.
const Tracker = preload("res://scripts/integration_c/c108_objective.gd")
const Combat = preload("res://scripts/integration/combat_bridge.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Bridge = preload("res://scripts/integration/dungeon_scene_bridge.gd")
var failures := 0
var completed := 0
var rejected := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var battle := Combat.new()
	if not battle.enable():
		push_error("Assembled Balance required")
		quit(1)
		return
	for row in Tracker.Registry.catalog().variants:
		var id: String = row.variantId
		var visit := "qa/"+id
		var zone := Node3D.new()
		root.add_child(zone)
		var prepared := Bridge.prepare(row.activityId,713,70,1,visit,battle)
		if prepared.is_empty():
			check(false,"bridge "+id)
			zone.free()
			continue
		var goal := Tracker.new()
		var run = prepared.run
		var ok := goal.configure(id,visit,run,prepared.profiles,zone)
		if Tracker.Pool.describe(id).kind == "relic":
			check(not ok and goal.status().is_empty(),"no relic by defeat")
			rejected += 1
		elif ok:
			check(not goal.configure(id,visit,run,prepared.profiles,zone),"single use")
			_exercise(goal,prepared,zone,visit)
			completed += 1
		else:
			check(false,"missing supported objective "+id)
		zone.free()
		await process_frame
	check(completed==10 and rejected==5,"all variants")
	print("108C ",completed," combat, ",rejected," relic / ",failures," failures")
	quit(1 if failures else 0)

func _exercise(goal: Tracker, prepared: Dictionary, zone: Node3D, visit: String) -> void:
	var run = prepared.run
	var spawns: Array = prepared.layout.spawns.duplicate(true)
	spawns.reverse()
	for s in spawns:
		var enemy := Enemy.new()
		enemy.boss = s.boss
		enemy.encounter_profile = prepared.profiles[s.id].duplicate(true)
		enemy.set_meta("reward_id",s.id)
		enemy.set_meta("dungeon_spawn_id",s.id)
		enemy.set_meta("dungeon_run_id",visit)
		zone.add_child(enemy)
		enemy.set_physics_process(false)
		check(goal.register_actor(enemy,s.id),"bind live actor")
		check(not goal.accepts(enemy,s.id,run),"living enemy")
		enemy.health.damage(enemy.health.maximum)
		enemy.set_meta("dungeon_run_id","previous")
		check(not goal.accepts(enemy,s.id,run),"stale visit")
		enemy.set_meta("dungeon_run_id",visit)
		enemy.encounter_profile.level = 0
		check(not goal.accepts(enemy,s.id,run),"forged profile")
		enemy.encounter_profile.level = s.level
		check(not goal.observe(enemy,s.id,run),"no receipt")
		check(goal.accepts(enemy,s.id,run) and run.record_defeat(s.id),"actual defeat")
		check(goal.observe(enemy,s.id,run),"confirmed")
		check(not goal.observe(enemy,s.id,run),"replay")
		if s.boss:
			check(goal.status().objectiveMet==(goal.status().kind=="guardian"),"early guardian")
			check(not goal.status().exitUnlocked and not run.can_exit(),"still sealed")
	check(goal.status().objectiveMet and goal.status().exitUnlocked and run.complete(),"one clear")
