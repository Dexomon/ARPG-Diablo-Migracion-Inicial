extends SceneTree
const View=preload("res://scripts/presentation_v2/impact_readability/impact_view.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var v:=View.new()
	root.add_child(v)
	var failed:=0
	for preset in ["standard","reduced","high_contrast","large_text"]:
		v.clear()
		v.preset(preset)
		v.bind_context("fixture","actor",true)
		for i in range(5):
			var e:={"confirmed":true,"visitId":"fixture","actorId":"actor","id":"normal/"+str(i),"nowMs":i,"outcome":"normal","displayAmount":100,"height":1.0}
			if not v.consume_confirmed(e) or v.consume_confirmed(e): failed+=1
		var critical:={"confirmed":true,"visitId":"fixture","actorId":"actor","id":"critical","nowMs":5,"outcome":"critical","displayAmount":200,"height":1.0}
		if not v.consume_confirmed(critical): failed+=1
		if v.inspection().active.size()!=5 or v.inspection().nodes!=16: failed+=1
		var blocked:=critical.merged({"id":"blocked","outcome":"blocked","displayAmount":null,"nowMs":6},true)
		if not v.consume_confirmed(blocked): failed+=1
		v.advance_delta(1.0)
		if not v.inspection().active.is_empty(): failed+=1
	v.clear()
	v.free()
	print("IMPACT_READABILITY failed=",failed)
	quit(0 if failed==0 else 1)
