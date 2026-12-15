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
	check(scene._rewards==null,"default isolated pilot")
	scene._reward_mode.button_pressed=true
	scene._load_region()
	var p=scene._actor
	var rewards=scene._rewards
	check(is_instance_valid(rewards) and is_instance_valid(scene._inventory_panel),"explicit economy")
	if rewards==null:
		scene.free();quit(1);return
	var member:Dictionary=scene._view.projection_snapshot().members[0]
	p.global_position=scene._view.position_for(member)
	for i in range(3):scene._population.tick()
	var actor=scene._population._live.get(member.id)
	check(is_instance_valid(actor),"actual enemy")
	if not is_instance_valid(actor):
		scene.free();quit(1);return
	var profile:Dictionary=actor.encounter_profile.duplicate(true)
	var old_gold:int=rewards.workshop.wallet_gold()
	var old_xp:float=p.progression.snapshot().totalXp
	actor.receive_hit(actor.health.maximum+actor.shield_remaining+1)
	var info:Dictionary=rewards.inspection()
	check(info.events==1 and info.completed==1,"canonical receipt")
	check(info.gold>old_gold and p.progression.snapshot().totalXp>old_xp,"income and XP")
	check(info.pieces==1 and info.bag==1,"canonical first drop")
	var event:Dictionary={"id":"region/"+member.id,"archetype":member.archetype,"activityId":"region","level":member.level,"elite":member.archetype=="élite"}
	var after:Dictionary=p.progression.export_state()
	check(rewards.record(event,profile,0) and rewards.inspection()==info and p.progression.export_state()==after,"replay no duplicate")
	var piece:Dictionary=rewards.inventory.bag()[0]
	check(rewards.loot.valid(piece),"verified item")
	var captured:Dictionary=rewards.capture_verified()
	check(not captured.is_empty(),"profile reconstruction")
	check(captured.inventory==rewards.inventory.export_state(),"exact ownership")
	scene.free()
	await process_frame
	print("WORLD_V2_REWARDS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
