extends SceneTree
const View=preload("res://scripts/presentation_v2/service_npc_motion/service_motion.gd")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var v:=View.new()
	root.add_child(v)
	var failed:=0
	for row in v.catalog():
		var snapshot:={"serviceId":row.serviceId,"visitId":"fixture","revision":1,"confirmed":true}
		if not v.configure(snapshot): failed+=1
		if v.inspection().clips.size()!=5: failed+=1
		for i in range(View.STATES.size()):
			var dto:=snapshot.merged({"sequence":i,"state":View.STATES[i]})
			if not v.consume(dto): failed+=1
			if v.consume(dto): failed+=1
		if not v.configure(snapshot.merged({"reducedMotion":true},true)): failed+=1
		v.set_paused(true)
		if not v.inspection().paused: failed+=1
		v.clear()
		if v.get_child_count()!=0: failed+=1
	v.free()
	print("SERVICE_MOTION failed=",failed)
	quit(0 if failed==0 else 1)
