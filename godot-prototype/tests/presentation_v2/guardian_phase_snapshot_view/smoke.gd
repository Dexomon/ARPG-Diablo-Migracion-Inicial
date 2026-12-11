extends SceneTree
const View = preload("res://scripts/presentation_v2/guardian_phase_snapshot_view/view.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var v = View.new()
	root.add_child(v)
	var s := {"boss":true,"name":"Fixture","phase":4,"shield":3,"shieldMax":10,"windup":true}
	for id in View.IDS:
		assert(v.consume(true,id,id,0,s))
		assert(not v.consume(true,id,id,0,s))
		assert(v.visible)
	assert(View.project(s).phase == "Fase 4")
	s.phase = 0
	assert(View.project(s).phase == "")
	s.phase = 5
	assert(View.project(s).is_empty())
	v.clear()
	assert(not v.visible)
	v.free()
	quit()
