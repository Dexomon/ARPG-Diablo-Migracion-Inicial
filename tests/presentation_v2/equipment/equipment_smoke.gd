extends SceneTree
const View=preload("res://scripts/presentation_v2/equipment/class_equipment_view.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var data: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(View.MANIFEST))
	var view:=View.new()
	root.add_child(view)
	for raw in data.profiles:
		var profile: Dictionary=raw.duplicate(true)
		profile.revision=int(profile.revision)
		check(view.configure(profile),"profile")
		var state:=view.inspection()
		check(state.classAvailable,"model import")
		check(state.states.size()==7,"seven slots")
		check(state.mountedNodes<=5,"bounded nodes")
		check(state.references<=5,"bounded references")
		check(state.shieldOrnament==profile.shieldOrnament,"ornament")
		check(view.get_child_count()==1,"one preview")
		check(view.configure(profile),"idempotence")
		var bad:=profile.duplicate(true)
		bad.equipment.arma.rarity="unknown"
		check(not view.configure(bad),"reject bad")
		check(view.inspection().snapshot==state.snapshot,"unchanged")
		bad=profile.duplicate(true)
		bad.equipment.erase("arma")
		check(not view.configure(bad),"same revision conflict")
		if not profile.reducedMotion:
			check(view.play_clip("attack"),"real clip")
			await process_frame
		else: check(not view.play_clip("attack"),"reduced")
		profile.revision+=1
		profile.equipment.erase("arma")
		check(view.configure(profile),"remove weapon")
		check(not view.inspection().states.has("arma"),"removed")
		check(view.get_child_count()==1,"no duplicate stage")
		view.clear()
		check(view.get_child_count()==0,"cleanup")
	check(view.inspection().cache.cached==0,"cache")
	view.free()
	print("EQUIPMENT_V2 ",checks-failures,"/",checks)
	quit(1 if failures else 0)
