extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
const Journal=preload("res://scripts/integration/world_v2_endgame_checkpoint.gd")
const RewardsCheckpoint=preload("res://scripts/integration/world_v2_reward_checkpoint.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->bool:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
	return ok
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var scene:=Scene.instantiate()
	root.add_child(scene)
	await process_frame
	_exercise(scene)
	scene.free()
	await process_frame
	print("WORLD_V2_JOURNAL_CHECKPOINT: ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func _exercise(scene)->void:
	scene._reward_mode.button_pressed=true
	scene._load_region()
	var p=scene._actor
	var ledger=scene._endgame
	if not check(is_instance_valid(scene._rewards) and is_instance_valid(ledger),"actual economy and journal"):return
	var members:Array=scene._view.projection_snapshot().members
	var killed:Array=[]
	for m in members:
		if m.archetype!="normal":continue
		p.global_position=scene._view.position_for(m)
		for i in range(3):scene._population.tick()
		var actor=scene._population._live.get(m.id)
		if not is_instance_valid(actor):continue
		actor.receive_hit(actor.health.maximum+actor.shield_remaining+1)
		killed.append(m)
		if killed.size()==3:break
	if not check(killed.size()==3,"three actual regional defeats"):return
	var gate:Dictionary={}
	for g in scene._view.projection_snapshot().layout.gates:
		if g.toZone=="hub/act-0":gate=g
	p.global_position=scene._view.position_for(gate)
	if not check(scene._travel_gate(),"actual refuge return"):return
	var reward_payload:=RewardsCheckpoint.capture(scene._rewards,scene._contracts)
	if not check(not reward_payload.is_empty(),"settled reward authority"):return
	var payload:=Journal.capture(ledger,scene._rewards,scene._contracts)
	if not check(not payload.is_empty(),"journal export"):return
	check(payload.sources.size()>=3 and payload.state.progress.k100==3,"actual points from three defeats")
	var restored_rewards:=RewardsCheckpoint.prepare(JSON.parse_string(JSON.stringify(reward_payload,"",true,true)),scene._battle)
	if not check(not restored_rewards.is_empty(),"restored economy"):return
	var json=JSON.parse_string(JSON.stringify(payload,"",true,true))
	var prepared:=Journal.prepare(json,restored_rewards.rewards,restored_rewards.board)
	if not check(not prepared.is_empty(),"journal JSON reconstruction"):return
	var restored=prepared.ledger
	check(restored.snapshot()==ledger.snapshot() and restored.inspection()==ledger.inspection(),"same journal and receipt counts")
	var first:Dictionary=killed[0]
	check(not restored.defeat({"id":"region/"+first.id,"archetype":first.archetype},p.progression.snapshot().level),"duplicate kill cannot advance journal")
	var bad:Dictionary=json.duplicate(true)
	bad.state.progress.k100+=1
	check(Journal.prepare(bad,restored_rewards.rewards,restored_rewards.board).is_empty(),"forged progress rejected")
	bad=json.duplicate(true)
	var source:Variant=bad.sources.keys()[0]
	var proof_id:String=bad.sources[source]
	bad.sources.erase(source)
	check(Journal.prepare(bad,restored_rewards.rewards,restored_rewards.board).is_empty(),"missing source rejected")
	bad=json.duplicate(true)
	bad.sources["defeat/foreign"]=proof_id
	check(Journal.prepare(bad,restored_rewards.rewards,restored_rewards.board).is_empty(),"unknown defeat rejected")
	bad=json.duplicate(true)
	bad.opens+=1
	check(Journal.prepare(bad,restored_rewards.rewards,restored_rewards.board).is_empty(),"altered season rejected")
	scene._endgame=restored
	scene._toggle_journal()
	check(scene._journal_open() and scene._endgame.snapshot()==payload.state,"actual journal consumes restored ledger")
	scene._close_journal()
