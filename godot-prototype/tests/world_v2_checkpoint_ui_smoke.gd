extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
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
func _gate(view,to:String)->Dictionary:
	for g in view.projection_snapshot().layout.gates:
		if g.toZone==to:return g
	return {}
func _run()->void:
	var scene:=Scene.instantiate()
	scene.checkpoint_directory="user://edran-v2-checkpoint-test-"+Crypto.new().generate_random_bytes(8).hex_encode()
	root.add_child(scene)
	await process_frame
	check(not scene._save_character() and not scene._resume_character(),"fresh default cannot save or load")
	scene._reward_mode.button_pressed=true
	scene._skill_mode.button_pressed=true
	_select(scene,"hub/act-0")
	var p=scene._actor
	check(scene._checkpoint_can_save(),"actual economy hub save enabled")
	p.global_position=scene._view.position_for(_gate(scene._view,"f0"))
	check(scene._travel_gate(),"actual regional travel")
	check(not scene._save_character(),"field save refused")
	var member:Dictionary=scene._view.projection_snapshot().members[0]
	p.global_position=scene._view.position_for(member)
	for i in range(3):scene._population.tick()
	var enemy=scene._population._live.get(member.id)
	check(is_instance_valid(enemy),"real enemy")
	if is_instance_valid(enemy):enemy.receive_hit(enemy.health.maximum+enemy.shield_remaining+1)
	p.global_position=scene._view.position_for(_gate(scene._view,"hub/act-0"))
	check(scene._travel_gate(),"return to hub")
	var old:Dictionary=p.progression.export_state()
	var bag:Dictionary=scene._rewards.inventory.export_state()
	var workshop:Dictionary=scene._rewards.workshop.snapshot()
	var skill:Dictionary=p.skill_authority.snapshot()
	check(scene._save_character() and scene._checkpoint_can_resume(),"verified isolated save")
	_select(scene,"f0")
	check(scene._rewards.inventory.bag_count()==0,"manual load fresh")
	check(scene._resume_character(),"actual scene checkpoint resume")
	p=scene._actor
	check(scene._journey.current()=="hub/act-0" and p.progression.export_state()==old,"same character progression")
	check(scene._rewards.inventory.export_state()==bag and scene._rewards.workshop.snapshot()==workshop,"same inventory and economy")
	check(p.skill_authority.snapshot()==skill and p.skill_runtime!=null,"same canonical skills")
	check(scene._rewards.inspection().events==0 and scene._contracts.snapshot().eventIds.is_empty() and scene._explored_regions.is_empty(),"explicit new expedition")
	check(scene._rift_stones==0 and scene._population.inspection().balanced,"no generated stones")
	for slot in range(2):DirAccess.remove_absolute(scene._checkpoint._store._path(slot))
	DirAccess.remove_absolute(scene.checkpoint_directory)
	scene.free()
	await process_frame
	print("WORLD_V2_CHECKPOINT_UI: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
