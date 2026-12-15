extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var scene:=Scene.instantiate()
	root.add_child(scene)
	await process_frame
	scene._reward_mode.button_pressed=true
	scene._load_region()
	var p=scene._actor
	var rewards=scene._rewards
	check(is_instance_valid(rewards),"explicit economy")
	if rewards==null:scene.free();quit(1);return
	var xp:=0.0
	for l in range(1,21):xp+=scene._balance.required("level",l)
	check(not p.progression.grant("test/old-region-level",xp).is_empty(),"raise actual progression")
	scene._refresh_reward_stats()
	var member:Dictionary=scene._view.projection_snapshot().members[0]
	p.global_position=scene._view.position_for(member)
	for i in range(3):scene._population.tick()
	var actor=scene._population._live.get(member.id)
	check(is_instance_valid(actor),"actual old-region enemy")
	if not is_instance_valid(actor):scene.free();quit(1);return
	var profile:Dictionary=actor.encounter_profile.duplicate(true)
	check(scene._battle.xp(profile,p.progression.snapshot().level)==0.0,"canonical zero XP")
	var old:Dictionary=p.progression.export_state()
	var gold:int=rewards.workshop.wallet_gold()
	actor.receive_hit(actor.health.maximum+actor.shield_remaining+1)
	var info:Dictionary=rewards.inspection()
	check(info.events==1 and info.completed==1,"all receipt legs settle")
	check(info.gold>gold,"income preserved")
	check(info.pieces==1 and info.bag==1,"loot preserved")
	check(p.progression.export_state()==old,"no fabricated XP receipt")
	var event:Dictionary={"id":"region/"+member.id,"archetype":member.archetype,"activityId":"region","level":member.level,"elite":member.archetype=="élite"}
	check(rewards.record(event,profile,0) and rewards.inspection()==info,"idempotent retry")
	check(not rewards.capture_verified().is_empty(),"reconstruct verified profile")
	scene.free()
	await process_frame
	print("WORLD_V2_ZERO_XP: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
