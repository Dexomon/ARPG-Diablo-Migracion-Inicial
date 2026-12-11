extends SceneTree
const View=preload("res://scripts/presentation_v2/rigs/rig_preview.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var view:=View.new()
	root.add_child(view)
	var weapons:={"guerrero":"mandoble","cazador":"arco","arcanista":"baculo"}
	for cls in weapons:
		for lod in [0,1]:
			var p:={"profileId":"qa/"+cls,"revision":lod,"classId":cls,"equipment":{"arma":{"baseId":weapons[cls],"rarity":"épico"}},"reducedMotion":false}
			for slot in View.SLOTS: p.equipment[slot]={"baseId":slot,"rarity":"legendario"}
			check(view.configure(p,lod),"configure")
			var state:=view.inspection()
			check(state.mode=="skin_candidate","actual skin import "+cls)
			check(state.boneCount>=16,"bones")
			check(state.parts.size()==5,"modular skin")
			check(state.weaponAttached,"socket")
			for clip in View.CLIPS:
				check(view.play_clip(clip),"clip "+clip)
				await process_frame
			p.revision+=1
			p.equipment.erase("arma")
			p.reducedMotion=true
			check(view.configure(p,lod),"remove")
			check(not view.inspection().weaponAttached,"no duplicate weapon")
			check(not view.play_clip("attack"),"reduced")
			check(view.get_child_count()==1,"one stage")
			view.clear()
			check(view.get_child_count()==0,"clear")
	var p:={"profileId":"qa/fallback","revision":0,"classId":"paladín","equipment":{}}
	check(view.configure(p),"fallback")
	check(view.inspection().mode=="fallback_020d","four remaining classes")
	view.clear()
	view.free()
	print("RIG_SMOKE ",checks-failures,"/",checks)
	quit(1 if failures else 0)
