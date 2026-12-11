extends SceneTree
const View=preload("res://scripts/presentation_v2/character_motion_quality/quality_view.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var v:=View.new()
	root.add_child(v)
	var failed:=0
	for r in v.catalog():
		for lod in [0,1]:
			var s:={"profileId":"fixture","classId":r.classId,"revision":1,"equipment":{"arma":{"baseId":r.weapon,"rarity":"común"}}}
			if not v.configure(s,lod): failed+=1; continue
			var info:=v.inspection()
			if info.ownedLibrary:
				var e:={"profileId":"fixture","revision":1,"sequence":1,"semantic":"turn","yaw":1.0,"confirmed":true}
				if not v.consume(e) or v.consume(e): failed+=1
				if not v.configure(s,lod) or v.inspection().sequence!=1: failed+=1
				if not v.consume(e.merged({"sequence":2,"semantic":"stance"},true)): failed+=1
			v.clear()
			if v.inspection().ownedLibrary: failed+=1
	v.free()
	print("CHARACTER_MOTION_QUALITY failed=",failed)
	quit(0 if failed==0 else 1)
