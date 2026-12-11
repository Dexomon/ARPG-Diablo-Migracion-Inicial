extends SceneTree
const View=preload("res://scripts/presentation_v2/skill_vfx_polish/polish_view.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var v:=View.new()
	root.add_child(v)
	var failed:=0
	var now:=0
	for preset in ["standard","reduced","high_contrast","large_text"]:
		v.preset(preset)
		for row in v._priority_rows.values():
			for i in range(row.operations.size()):
				var spec:=v.describe(row.skillId,int(row.runeIndex),i)
				if spec.is_empty(): failed+=1; continue
				var e:={"confirmed":true,"id":"sample/"+str(now),"skillId":row.skillId,"runeIndex":int(row.runeIndex),"operationIndex":i,"nowMs":now,"position":Vector3.ZERO,"direction":Vector3.FORWARD,"durationMs":200,"radius":1.5,"phase":"effect"}
				var result:=v.consume(e)
				if not result.get("visual",false): failed+=1
				if v.inspection().polishedActive!=1: failed+=1
				now+=250
				v.advance(now)
		v.clear()
	v.free()
	print("SKILL_POLISH failed=",failed)
	quit(0 if failed==0 else 1)
