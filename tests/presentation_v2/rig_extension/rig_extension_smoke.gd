extends SceneTree
const View=preload("res://scripts/presentation_v2/rig_extension/rig_extension_view.gd")
var failures:=0
func check(ok:bool,message:String)->void:
	if not ok:
		failures+=1
		push_error(message)
func _initialize()->void:
	call_deferred("run")
func run()->void:
	var view:=View.new()
	root.add_child(view)
	var weapons:={"guerrero":"mandoble","cazador":"arco","arcanista":"baculo","paladín":"maza","asesino":"garras","nigromante":"guadana","monje":"nudillos"}
	for cls in weapons:
		for lod in [0,1]:
			var dto:={"profileId":"qa/"+cls+"/"+str(lod),"revision":0,"classId":cls,"equipment":{"arma":{"baseId":weapons[cls],"rarity":"épico"}},"reducedMotion":false}
			for slot in View.SLOTS: dto.equipment[slot]={"baseId":slot,"rarity":"legendario"}
			check(view.configure(dto,lod),"configure "+cls)
			var r:=view.inspection()
			check(r.mode=="skin_candidate","import skin "+cls)
			check(r.boneCount==(17 if cls in ["asesino","monje"] else 16),"joints")
			check(r.parts.size()==5,"parts")
			check(r.weaponAttachments==(2 if cls in ["asesino","monje"] else 1),"sockets")
			for clip in View.CLIPS:
				check(view.play_clip(clip),"clip "+clip)
				await process_frame
			dto.revision+=1
			dto.equipment.erase("arma")
			dto.reducedMotion=true
			check(view.configure(dto,lod),"remove weapon")
			check(view.inspection().weaponAttachments==0,"removed")
			check(not view.play_clip("attack"),"reduced motion")
			view.clear()
			check(view.get_child_count()==0,"cleanup")
	var fallback:={"profileId":"qa/fallback","revision":0,"classId":"asesino","equipment":{"arma":{"baseId":"daga","rarity":"épico"}}}
	check(view.configure(fallback),"fallback")
	check(view.inspection().mode=="fallback_020d","unverified dagger")
	view.clear()
	view.queue_free()
	await process_frame
	quit(0 if failures==0 else 1)
