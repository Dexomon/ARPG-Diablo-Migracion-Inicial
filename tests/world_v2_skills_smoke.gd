extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
const Catalog=preload("res://scripts/skill_core/skill_catalog.gd")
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
	check(scene._actor.skill_runtime==null,"legacy default")
	scene._skill_mode.button_pressed=true
	scene._load_region()
	var p=scene._actor
	check(p.skill_runtime!=null and p.skill_authority.snapshot().slots.size()==6,"six real slots")
	check(not scene._skill_edit_allowed(),"field edit rejected")
	var locked:=0
	for i in range(6):
		var q:Dictionary=p.skill_runtime.inspection(i)
		if q.reason=="locked":
			locked+=1
			check(not p.skill_runtime.cast(i),"locked cannot cast")
	check(locked>0,"level gates")
	scene._level70.button_pressed=true
	_select(scene,"hub/act-4")
	p=scene._actor
	check(scene._skill_edit_allowed() and p.progression.snapshot().level==70,"safe edit at level 70")
	var authority=p.skill_authority
	var state:Dictionary=authority.snapshot()
	var id:String=state.slots[0]
	check(authority.select_rune(id,0,state.revision),"rune selection")
	check(not authority.assign(1,id,state.revision),"stale revision refused")
	var before:Dictionary=authority.snapshot()
	var result:bool=p.skill_runtime.cast(0)
	check(result and p.skill_runtime.inspection(0).remaining>0,"real cast and cooldown")
	p.skill_timer=0
	check(scene._start_rift(false),"travel with skill runtime")
	check(scene._actor==p and p.skill_authority.snapshot()==before,"same loadout")
	check(p.skill_runtime._jobs.is_empty() and p.skill_runtime._zones.is_empty() and p.skill_runtime._flights.is_empty(),"no old effects")
	check(p.skill_runtime.inspection(0).remaining>0,"cooldown preserved")
	check(not scene._skill_edit_allowed(),"rift edit rejected")
	scene.free()
	await process_frame
	print("WORLD_V2_SKILLS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
