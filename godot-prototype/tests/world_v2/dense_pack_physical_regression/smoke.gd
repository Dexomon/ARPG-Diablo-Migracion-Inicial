extends SceneTree
const Scene = preload("res://tools/world_v2/combat_preview.tscn")
const WaitList = preload("res://scripts/world_v2/dense_pack_physical_regression/wait_list.gd")
const Population = preload("res://scripts/integration/world_v2_population.gd")
var failures := 0
func check(ok: bool, label: String) -> bool:
	if not ok:
		failures+=1
		printerr(label)
	return ok

func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var queue := WaitList.new()
	var far := {"key":"old","size":12,"distance":400.0}
	var close := {"key":"new","size":11,"distance":1.0}
	queue.order([far],16)
	check(WaitList.select(queue.order([close,far],16),16)==["old"],"continuous wait")
	queue.order([],16)
	check(WaitList.select(queue.order([close,far],16),16)==["new"],"reset out of range")
	var arena = load("res://scenes/refuge_start.tscn").instantiate()
	arena.checkpoints_enabled=false
	arena.calibrated_requested=true
	root.add_child(arena)
	current_scene=arena
	await physics_frame
	arena.player.global_position=arena.RefugeView.LOCATIONS.world+Vector3(0,.1,0)
	await physics_frame
	if check(arena._start_region("f0",713),"arena gate"):
		var start: Dictionary=arena.region_population_snapshot()
		var pos: Vector3=arena._region_spawn_pending[0].pos
		arena.player.global_position=pos
		for tick in 4:
			arena._tick_region_population(0.0,true)
			var info: Dictionary=arena.region_population_snapshot()
			check(info.balanced and info.lastBatch<=arena.REGION_SPAWN_BATCH,"arena budget")
		var end: Dictionary=arena.region_population_snapshot()
		print("Arena pending ",start.pending," -> ",end.pending," live ",end.liveNodes," dormant ",end.dormant)
		check(end.pending<start.pending,"arena physical progress")
	arena.free()
	await process_frame
	var scene := Scene.instantiate()
	root.add_child(scene)
	await process_frame
	if check(is_instance_valid(scene._population),"requires published Balance and Loot"): _visit(scene)
	scene.free()
	await process_frame
	print("180B failures=",failures)
	quit(0 if failures==0 else 1)

func _gate(scene, target: String) -> bool:
	for g in scene._view.projection_snapshot().layout.gates:
		if g.toZone==target:
			scene._actor.global_position=scene._view.position_for(g)
			return scene._travel_gate()
	return false

func _visit(scene) -> void:
	var pop: Population=scene._population
	var cluster := []
	for key in pop._pending:
		var pos: Vector3=pop._pending[key][0].pos
		var near := pop._nearby_pending(pos)
		if near.size()<4: continue
		scene._actor.global_position=pos
		cluster=near.slice(0,4)
		break
	if not check(cluster.size()==4,"four neighbouring groups"): return
	var tracked := {}
	for g in cluster:
		tracked[g.key]=pop._pending[g.key].map(func(row):return row.spawn.id)
	var key: String=cluster[0].key
	_measure(scene,tracked,"first")
	if not check(pop._live_groups.has(key),"anchor spawned"): return
	var dead: String=tracked[key][0]
	var hurt: String=tracked[key][1]
	var killed=pop._live[dead]
	var alive=pop._live[hurt]
	alive.receive_hit(alive.shield_remaining+1)
	var state: Dictionary=alive.v2_survivor_state()
	killed.receive_hit(killed.health.maximum+killed.shield_remaining+1)
	if not check(pop.defeated_ids().has(dead) and pop.inspection().pending>0 and alive.health.current<alive.health.maximum,"mixed ledger"):return
	var pos: Vector3=scene._actor.global_position
	if not check(_gate(scene,"hub/act-0") and _gate(scene,"f0"),"physical gates"):return
	scene._actor.global_position=pos
	tracked[key].erase(dead)
	_measure(scene,tracked,"return")
	pop=scene._population
	check(pop.defeated_ids().has(dead) and not pop._live.has(dead),"no respawn")
	check(pop._live.has(hurt) and pop._live[hurt].v2_survivor_state()==state,"same wounded survivor")

func _measure(scene, tracked: Dictionary, label: String) -> void:
	var pop: Population=scene._population
	var origin: Vector3=scene._actor.global_position
	var queue := WaitList.new()
	var waits := {}
	for tick in 6:
		var near := pop._nearby_pending(origin)
		for group in near: group["size"]=pop._pending[group.key].size()
		for item in queue.order(near,Population.BATCH):
			if tracked.has(item.key): waits[item.key]=item
		var count := pop.tick()
		check(count<=Population.BATCH and pop.inspection().balanced,"V2 batch")
		for key in tracked:
			var live := 0
			for id in tracked[key]:
				if pop._live.has(id) and pop._live[id].health.alive(): live+=1
			check(live==0 or live==tracked[key].size(),"atomic group "+key)
	var missing := 0
	for ids in tracked.values():
		for id in ids:
			if not pop._live.has(id): missing+=1
	print(label," waits=",JSON.stringify(waits)," missing=",missing," pendingMap=",pop.inspection().pending)
	check(missing==0,"unmaterialized within six ticks")
