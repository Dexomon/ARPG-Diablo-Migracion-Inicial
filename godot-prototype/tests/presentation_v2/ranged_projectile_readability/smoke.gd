extends SceneTree
const View = preload("res://scripts/presentation_v2/ranged_projectile_readability/view.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var v = View.new()
	root.add_child(v)
	var row := {"confirmed":true,"id":"fixture","classId":"cazador","position":Vector3.ZERO,"heading":Vector3.FORWARD}
	assert(v.consume({"confirmed":true,"visitId":"a","revision":0,"flights":[row]}))
	assert(v.inspection().active == 1)
	assert(not v.consume({"confirmed":true,"visitId":"a","revision":0,"flights":[]}))
	row.classId = "guerrero"
	assert(not v.consume({"confirmed":true,"visitId":"a","revision":1,"flights":[row]}))
	assert(v.inspection().active == 1)
	v.clear()
	assert(v.inspection().active == 0)
	v.free()
	quit()
