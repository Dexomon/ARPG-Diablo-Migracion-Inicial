extends SceneTree
const Motion=preload("res://scripts/presentation_v2/creature_motion/motion_preview.gd")
const Badge=preload("res://scripts/presentation_v2/creature_motion/boss_badge.gd")
const Boss=preload("res://scripts/boss_core/boss_catalog.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
func _initialize()->void: call_deferred("_run")
func _run()->void:
	var registry:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://assets/edran_creatures_v2/registry.json"))
	var motion:=Motion.new()
	root.add_child(motion)
	var keys:Dictionary={}
	for id in registry.entries:
		var key:String=registry.entries[id].modelKey
		if keys.has(key): continue
		keys[key]=true
		for lod in [0,1]:
			check(motion.configure(id,lod,false),"configure "+id)
			var info:=motion.inspection()
			if key=="frost_guardian":
				check(info.mode in ["original_clips","anatomical_candidate"],"preserve existing skin")
			else:
				check(info.mode=="anatomical_candidate","anchors/import "+key)
				check(info.clipCount==5,"five clips")
				for clip in Motion.CLIPS:
					check(motion.play_clip(clip),"clip")
					check(motion.seek_fraction(0.5),"pose seek")
			check(motion.get_child_count()==1,"owned copy")
			motion.clear()
			check(motion.get_child_count()==0,"cleanup")
		check(motion.configure(id,0,true),"reduced")
		check(not motion.play_clip("attack"),"no motion")
		motion.clear()
	motion.free()
	var badge:=Badge.new()
	root.add_child(badge)
	for b in Boss.list_bosses():
		check(badge.configure(b.id,"qa/boss"),"configure boss")
		var count:=int(b.legacyParams.get("projectiles",b.legacyParams.get("markers",b.legacyParams.get("requestedMinions",1))))
		var intent:={"id":"qa/boss/boss/1/warning","kind":"warning","mechanicId":b.legacyParams.skill,"shape":b.shape,"atMs":0,"dueMs":b.warningMs,"phase":0,"count":count}
		check(badge.consume(intent,Vector3.ZERO),"confirmed warning")
		check(badge.inspection().visible,"badge")
		check(not badge.consume(intent,Vector3.ZERO),"dedup")
		check(badge.advance(b.warningMs),"deadline")
		check(not badge.inspection().visible,"hidden")
		var cancel:=intent.duplicate()
		cancel.kind="cancel"
		cancel.id="qa/boss/boss/1/cancel"
		cancel.atMs=b.warningMs
		cancel.count=0
		check(badge.consume(cancel,Vector3.ZERO),"confirmed cancellation")
		var phase:={"id":"qa/boss/boss/2/phase","kind":"phase","mechanicId":"phase-1","shape":"none","atMs":b.warningMs,"dueMs":b.warningMs,"phase":1,"count":0}
		check(badge.consume(phase,Vector3.ZERO),"confirmed phase")
		check(badge.inspection().phase==1,"phase state")
		check(badge.inspection().hazardMeshes==0,"no duplicate geometry")
		badge.clear()
	badge.free()
	print("MOTION_SMOKE ",checks-failures,"/",checks)
	quit(1 if failures else 0)
