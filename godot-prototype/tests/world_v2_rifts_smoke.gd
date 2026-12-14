extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
const Rift=preload("res://scripts/integration/world_v2_rift_pilot.gd")
const ActivitiesCheckpoint=preload("res://scripts/integration/world_v2_activity_checkpoint.gd")
const View=preload("res://scripts/presentation_v2/v2_rift_progress_view/progress.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _select(scene,id:String)->void:
	for i in range(scene._regions.size()):
		if scene._regions[i].id==id:
			scene._choice.select(i)
			scene._load_region()
			return
func _run()->void:
	var scene:=Scene.instantiate()
	root.add_child(scene)
	await process_frame
	check(not scene._start_rift(false),"field entry rejected")
	_select(scene,"hub/act-0")
	check(not scene._start_rift(true),"extreme level and stone gate")
	var p=scene._actor
	var origin:Vector3=p.global_position
	check(scene._start_rift(false),"normal actual entry")
	var r=scene._dungeon
	check(r is Rift and r.snapshot().context.activityType=="rift" and r.snapshot().progressUnits==0,"canonical normal run")
	check(View.project(r.snapshot(),true).timerMs==null,"normal hides timer")
	p.global_position=r.exit_position()
	check(not scene._return_dungeon(),"locked exit")
	var waves:=0
	while r.snapshot().state=="active" and waves<50:
		for id in r._actors.keys():
			var actor=r._actors[id]
			actor.receive_hit(actor.health.maximum+actor.shield_remaining+1)
		r.advance(.1)
		waves+=1
	check(r.snapshot().state=="won" and r.snapshot().progressUnits==1000 and r.snapshot().result.reason=="guardian","actual waves and guardian")
	check(r.snapshot().registered.size()<=512 and not r.snapshot().rewardEnabled,"canonical bounds and no reward")
	p.global_position=r.exit_position()
	check(scene._return_dungeon() and scene._actor==p and p.global_position==origin,"return same character")
	check(scene._last_rift_result.won and scene._last_rift_result.activityType=="rift","real result")
	scene._level70.button_pressed=true
	scene._reward_mode.button_pressed=true
	_select(scene,"hub/act-4")
	p=scene._actor
	check(p.progression.snapshot().level==70 and scene._journey.difficulty()==3 and scene._rift_stones==1,"explicit temporary high-level mode")
	check(scene._start_rift(true) and scene._rift_stones==0,"extreme actual entry consumes test stone")
	r=scene._dungeon
	check(r.snapshot().context.tier==1 and r.snapshot().remainingMs==900000 and View.project(r.snapshot(),true).timerMs==900000,"canonical deadline")
	r.advance(900.0)
	check(r.snapshot().state=="failed" and r.snapshot().result.reason=="timeout" and r._actors.is_empty(),"timeout stops combat")
	p.global_position=r.entrance()
	check(scene._return_dungeon() and not scene._start_rift(true),"return and no duplicate stone")
	var journey_state:Dictionary=scene._journey.visit_snapshot(scene._view,p,scene._population)
	var payload:=ActivitiesCheckpoint.capture(scene._journey,journey_state.visits,scene._rewards,scene._dungeon_results,scene._rift_results,scene._rift_serial,scene._rift_initial_stones,scene._rift_stones,scene._last_rift_result)
	check(not payload.is_empty() and payload.initialStones==1 and payload.stones==0,"timed-out extreme preserves consumed stone")
	if not payload.is_empty():
		var bad:=payload.duplicate(true)
		bad.stones=1
		check(ActivitiesCheckpoint.prepare(bad,scene._journey,journey_state.visits,scene._rewards).is_empty(),"cannot recover consumed stone")

	scene.free()
	await process_frame
	print("WORLD_V2_RIFTS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
