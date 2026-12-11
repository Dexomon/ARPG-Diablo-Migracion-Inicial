extends SceneTree
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
const Player=preload("res://scripts/player.gd")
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
	check(scene._actor is Player and scene._actor.calibrated,"actual canonical player")
	check(is_instance_valid(scene._population) and scene._population.inspection().balanced,"initial population")
	check(scene._actor.progression.snapshot().level==1,"first region level")
	var index:=-1
	for i in range(scene._regions.size()):
		if scene._regions[i].actIndex==4:
			index=i
			break
	check(index>=0,"act five selectable")
	if index>=0:
		scene._choice.select(index)
		scene._class_choice.select(1)
		scene._load_region()
		await process_frame
		check(scene._actor.character_class=="cazador" and scene._actor.calibrated and scene._actor.progression.snapshot().level==57,"fresh ranged class and canonical level")
		check(is_instance_valid(scene._population) and scene._population.inspection().balanced,"new region roster")
		check(is_instance_valid(scene._actor.basic_flights),"real ranged flight component")
		check(not scene._population.inspection().rewardEnabled,"no rewards")
	scene.free()
	await process_frame
	print("WORLD_V2_COMBAT_PREVIEW: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
