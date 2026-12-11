extends SceneTree
const View=preload("res://scripts/presentation_v2/creature_motion_quality/quality_view.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var v:=View.new()
	root.add_child(v)
	var failed:=0
	for r in v.catalog():
		for variant in View.VARIANTS:
			for lod in [0,1]:
				if not v.configure_quality(r.representative,lod,variant): failed+=1; continue
				var info:=v.inspection()
				if info.mode=="anatomical_candidate" and not info.recoveryAvailable: failed+=1
				var e:={"confirmed":true,"id":"sample","creatureId":r.representative,"sequence":1,"semantic":"walk"}
				if info.mode=="anatomical_candidate":
					if not v.consume(e) or v.consume(e): failed+=1
					if not v.consume(e.merged({"sequence":2,"semantic":"recovery"},true)): failed+=1
				v.clear()
				if v.get_child_count()!=0: failed+=1
	v.free()
	print("CREATURE_MOTION_QUALITY failed=",failed)
	quit(0 if failed==0 else 1)
