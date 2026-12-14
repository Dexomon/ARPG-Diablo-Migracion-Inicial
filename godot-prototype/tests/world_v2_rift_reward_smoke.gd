extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
const RewardCheckpoint=preload("res://scripts/integration/world_v2_reward_checkpoint.gd")
const ActivitiesCheckpoint=preload("res://scripts/integration/world_v2_activity_checkpoint.gd")
const JourneyCodec=preload("res://scripts/integration/world_v2_journey_codec.gd")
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
	scene._reward_mode.button_pressed=true
	_select(scene,"hub/act-0")
	var p=scene._actor
	var rewards=scene._rewards
	check(is_instance_valid(rewards) and scene._start_rift(false),"actual normal rift with economy")
	if rewards==null or not is_instance_valid(scene._dungeon):scene.free();quit(1);return
	var r=scene._dungeon
	check(not rewards.record_rift(r._run),"active run rejected")
	var waves:=0
	while r.snapshot().state=="active" and waves<50:
		for id in r._actors.keys():
			var actor=r._actors[id]
			actor.receive_hit(actor.health.maximum+actor.shield_remaining+1)
		r.advance(.1)
		waves+=1
	check(r.snapshot().state=="won","actual guardian defeat")
	var before:Dictionary=rewards.inspection()
	var xp:Dictionary=p.progression.export_state()
	var run=r._run
	p.global_position=r.exit_position()
	check(scene._return_dungeon(),"return to hub")
	var after:Dictionary=rewards.inspection()
	var receipt:Dictionary=rewards.activity_receipt(run.result().receiptId)
	check(receipt.complete and receipt.source=="fisura","confirmed canonical result receipt")
	check(after.gold>before.gold and after.pieces==before.pieces+1 and after.completed==before.completed+1,"canonical activity income and piece")
	check(p.progression.export_state()==xp,"no invented extra XP")
	check(rewards.record_rift(run) and rewards.inspection()==after,"terminal replay inert")
	var payload:=RewardCheckpoint.capture(rewards,scene._contracts)
	check(not payload.is_empty(),"verified rift session capture")
	if not payload.is_empty():
		var decoded=JSON.parse_string(JSON.stringify(payload,"",true,true))
		var restored:=RewardCheckpoint.prepare(decoded,scene._battle)
		check(not restored.is_empty(),"restore actual rift receipt")
		if not restored.is_empty():
			check(restored.rewards.activity_receipt(run.result().receiptId)==receipt,"preserved activity receipt")
			check(restored.rewards.record_rift(run) and restored.rewards.inspection()==after,"restored rift replay inert")

	check(scene._start_rift(false),"second run")
	r=scene._dungeon
	r._run.abandon(0,"abandon")
	check(not rewards.record_rift(r._run) and rewards.inspection()==after,"failed run rejected")
	p.global_position=r.entrance()
	check(scene._return_dungeon(),"return from abandoned rift")
	var world:Dictionary=scene._journey.capture_checkpoint(scene._view,p,scene._population,scene._battle)
	var decoded:=JourneyCodec.decode(world,scene._battle)
	if not decoded.is_empty():
		var activity_data:=ActivitiesCheckpoint.capture(scene._journey,decoded.visits,rewards,scene._dungeon_results,scene._rift_results,scene._rift_serial,scene._rift_initial_stones,scene._rift_stones,scene._last_rift_result)
		check(not activity_data.is_empty(),"capture won and abandoned rifts")
		if not activity_data.is_empty():
			var json=JSON.parse_string(JSON.stringify(activity_data,"",true,true))
			var prepared:=ActivitiesCheckpoint.prepare(json,scene._journey,decoded.visits,rewards)
			check(prepared.get("rifts",{})==scene._rift_results and prepared.get("lastRift",{})==scene._last_rift_result,"terminal histories survive JSON")
			var bad:Dictionary=json.duplicate(true)
			bad.rifts.erase("pilot-rift/1")
			check(ActivitiesCheckpoint.prepare(bad,scene._journey,decoded.visits,rewards).is_empty(),"missing completed run rejected")
			bad=json.duplicate(true)
			bad.stones=1
			check(ActivitiesCheckpoint.prepare(bad,scene._journey,decoded.visits,rewards).is_empty(),"extra stone rejected")
			bad=json.duplicate(true)
			bad.lastRift.elapsedMs+=1
			check(ActivitiesCheckpoint.prepare(bad,scene._journey,decoded.visits,rewards).is_empty(),"forged debrief rejected")
	else:
		check(false,"canonical refuge for activity history")

	scene.free()
	await process_frame
	print("WORLD_V2_RIFT_REWARD: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
