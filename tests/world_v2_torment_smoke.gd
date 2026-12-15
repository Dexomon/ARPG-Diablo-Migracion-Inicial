extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
const Journey=preload("res://scripts/integration/world_v2_journey.gd")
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
	var bad:=Journey.new()
	check(not bad.configure("f0",42,69,3,4),"Torment below 70 rejected")
	check(not bad.configure("f0",42,70,3,24),"invalid index rejected")
	check(not bad.configure("f0",42,70,0,23),"geometry separation enforced")
	var previous:float=0.0
	for d in range(24):
		var profile:Dictionary=scene._battle.encounter(70,d,"normal")
		check(not profile.is_empty() and profile.difficultyIndex==d and float(profile.health)>previous,"canonical difficulty "+str(d))
		previous=float(profile.health)
	scene._level70.button_pressed=true
	scene._torment_choice.select(20)
	for i in range(scene._regions.size()):
		if scene._regions[i].id=="f4":scene._choice.select(i);break
	scene._load_region()
	var p=scene._actor
	check(p.progression.snapshot().level==70 and scene._journey.difficulty()==3 and scene._journey.combat_difficulty()==23,"explicit T20")
	check(scene._rewards==null and scene._view.context().difficultyIndex==3,"no test entitlement persistence")
	check(scene._population.inspection().combatDifficultyIndex==23,"actual population T20")
	var row:Dictionary=scene._view.projection_snapshot().members[0]
	p.global_position=scene._view.position_for(row)
	for i in range(3):scene._population.tick()
	var actor=scene._population._live.get(row.id)
	check(is_instance_valid(actor),"actual actor")
	if is_instance_valid(actor):
		check(actor.encounter_profile==scene._battle.encounter(row.level,23,row.archetype),"exact Balance profile")
	var gate:Dictionary={}
	for g in scene._view.projection_snapshot().layout.gates:
		if g.toZone=="hub/act-4":gate=g
	check(not gate.is_empty(),"hub route")
	if not gate.is_empty():
		p.global_position=scene._view.position_for(gate)
		check(scene._travel_gate() and scene._journey.current()=="hub/act-4","physical hub travel")
		check(scene._start_rift(false),"normal rift at T20")
		if scene._dungeon!=null:
			check(scene._dungeon.layout_snapshot().difficultyIndex==3,"rift geometry capped")
	scene.free()
	await process_frame
	print("WORLD_V2_TORMENT: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
