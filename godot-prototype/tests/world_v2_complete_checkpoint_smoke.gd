extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
const Full=preload("res://scripts/integration/world_v2_complete_checkpoint.gd")
const Player=preload("res://scripts/player.gd")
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
	var directory:=Full.TEST_PREFIX+Crypto.new().generate_random_bytes(8).hex_encode()
	var store:=Full.new(directory)
	_exercise(scene,store)
	for slot in range(2):DirAccess.remove_absolute(store._store._path(slot))
	DirAccess.remove_absolute(directory)
	scene.free()
	await process_frame
	print("WORLD_V2_COMPLETE_CHECKPOINT: ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func _exercise(scene,store:Full)->void:
	scene._reward_mode.button_pressed=true
	scene._skill_mode.button_pressed=true
	scene._load_region()
	var p:Player=scene._actor
	check(Full.capture(scene).is_empty(),"field capture rejected")
	var m:Dictionary=scene._view.projection_snapshot().members[0]
	p.global_position=scene._view.position_for(m)
	scene._map.update_marker(scene._view.cell_at(p.global_position))
	for i in range(3):scene._population.tick()
	var actor=scene._population._live.get(m.id)
	if not check(is_instance_valid(actor),"actual regional actor"):return
	actor.receive_hit(actor.health.maximum+actor.shield_remaining+1)
	var gate:Dictionary={}
	for g in scene._view.projection_snapshot().layout.gates:
		if g.toZone=="hub/act-0":gate=g
	p.global_position=scene._view.position_for(gate)
	if not check(scene._travel_gate(),"actual refuge return"):return
	p.health.damage(2)
	p.stamina=55.0
	p.potion_cooldown=7.0
	p.abilities.resource=43.0
	p.skill_runtime._cooldowns["test"]=2.0
	check(Full.capture(scene).is_empty(),"cooldown cannot be reset through checkpoint")
	p.skill_runtime._cooldowns.clear()
	var payload:=Full.capture(scene)
	if not check(not payload.is_empty(),"complete actual expedition capture"):return
	check(payload.journey.visits.f0.defeated.has(m.id) and payload.journal.state.progress.k100==1,"cross-linked world and journal")
	if not check(store.save(payload,scene._battle),"first verified disk checkpoint"):return
	var loaded:=store.load_latest(scene._battle)
	if not check(not loaded.is_empty() and loaded.sequence==1,"first semantic readback"):return
	check(loaded.journey.defeated_for("f0").has(m.id) and loaded.rewards.workshop_owner()==scene._rewards.workshop_owner(),"same expedition identity")
	check(loaded.player.hp==p.health.current and loaded.player.position==p.global_position and loaded.player.resource==43.0 and loaded.player.potion==7.0,"player state normalized")
	check(loaded.exploration.history.f0==scene._explored_regions.f0 and loaded.journal.snapshot()==scene._endgame.snapshot(),"exploration and journal preserved")
	var fresh:=Player.new()
	fresh.character_class=p.character_class
	fresh.calibrated=true
	fresh.combat_bridge=scene._battle
	fresh.progression=loaded.rewards.progression_authority()
	scene.add_child(fresh)
	fresh.stat_preview=loaded.rewards.preview()
	check(fresh.apply_calibrated_stats(true) and Full.apply_player(fresh,loaded.player),"fresh actor consumes prepared state")
	check(fresh.health.current==p.health.current and fresh.stamina==55.0 and fresh.potion_cooldown==7.0 and fresh.abilities.resource==43.0,"no refill on restored actor")
	fresh.free()
	var bad:Dictionary=payload.duplicate(true)
	bad.journey.visits.f0.defeated.clear()
	check(Full.prepare(bad,scene._battle).is_empty(),"world cannot omit rewarded defeat")
	bad=payload.duplicate(true)
	bad.player.hp=0
	check(Full.prepare(bad,scene._battle).is_empty(),"dead actor checkpoint rejected")
	bad=payload.duplicate(true)
	bad.player.position=[999999,0,999999]
	check(Full.prepare(bad,scene._battle).is_empty(),"invalid refuge position rejected")
	bad=payload.duplicate(true)
	bad.journal={}
	check(Full.prepare(bad,scene._battle).is_empty(),"partial payload rejected")
	p.stamina=61.0
	var second:=Full.capture(scene)
	if not check(not second.is_empty() and store.save(second,scene._battle),"second complete checkpoint"):return
	var latest:=store.load_latest(scene._battle)
	check(latest.get("sequence")==2 and latest.player.stamina==61.0,"newest valid checkpoint")
	bad=latest.payload.duplicate(true)
	bad.player.maxHp+=1
	check(store._store.save(bad,latest.slot),"inject semantic corruption in test directory")
	var fallback:=store.load_latest(scene._battle)
	check(fallback.get("sequence")==2 and fallback.player.stamina==61.0,"fallback preserves previous valid complete checkpoint")
	check(store.save(second,scene._battle) and store.load_latest(scene._battle).sequence==4,"repair preserves valid slot")
	check(not Full.new("user://edran-world-v2-character").save(payload,scene._battle),"character journal path protected")
