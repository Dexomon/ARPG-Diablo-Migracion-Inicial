extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
const Pilot=preload("res://scripts/integration/world_v2_dungeon_pilot.gd")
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
	check(not scene._enter_dungeon(),"not an arbitrary entrance")
	var index:=-1
	for i in range(scene._regions.size()):
		if scene._regions[i].id=="r0":
			index=i
			break
	check(index>=0,"ruins selectable")
	scene._choice.select(index)
	scene._load_region()
	var p=scene._actor
	var site:Dictionary=scene._entrance_site()
	check(not site.is_empty(),"ruins threshold")
	if site.is_empty():
		scene.free()
		quit(1)
		return
	var origin:Vector3=scene._view.position_for(site)
	p.global_position=origin
	var member:Dictionary=scene._view.projection_snapshot().members[0]
	p.global_position=scene._view.position_for(member)
	scene._population.tick()
	var actor=scene._population._live.get(member.id)
	if is_instance_valid(actor):actor.receive_hit(actor.health.maximum+actor.shield_remaining+1)
	check(scene._population.defeated_ids().has(member.id),"regional defeat")
	p.global_position=origin
	p.health.damage(1)
	var hp:int=p.health.current
	var before_world: Dictionary = scene._journey.world_progress(scene._view,p,scene._population)
	check(scene._enter_dungeon(),"physical contact start")
	check(not before_world.is_empty() and scene._journey.world_progress(null,p,null,scene._return_region)==before_world,"actual nested world ledger")
	var d=scene._dungeon
	check(is_instance_valid(d) and scene._actor==p and p.health.current==hp and not d.snapshot().rewardEnabled,"same player without rewards")
	p.global_position=d.exit_position()
	check(not scene._return_dungeon(),"locked exit")
	for id in d._actors.keys():
		var enemy=d._actors[id]
		enemy.receive_hit(enemy.health.maximum+enemy.shield_remaining+1)
	check(d.snapshot().exitUnlocked and d.snapshot().remaining==0,"canonical completion")
	check(scene._return_dungeon(),"return from unlocked exit")
	check(scene._view.context().zoneId=="r0" and p.global_position==origin and p.health.current==hp,"exact return")
	check(scene._population.defeated_ids().has(member.id) and scene._population.inspection().balanced,"regional population preserved")
	check(scene._journey.world_progress(scene._view,p,scene._population)==before_world,"nested defeats excluded from regional progress")
	check(scene._dungeon_results.get(site.siteId)=="completed" and not scene._enter_dungeon(),"no repeat")
	check(Pilot.activity_for_level(1)=="crypt" and Pilot.activity_for_level(10)=="ruins" and Pilot.activity_for_level(20)=="caverns","canonical level variants")
	scene.free()
	await process_frame
	print("WORLD_V2_DUNGEON: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
