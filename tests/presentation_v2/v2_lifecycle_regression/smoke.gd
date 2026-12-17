extends SceneTree
const Q=preload("res://scripts/presentation_v2/v2_lifecycle_regression/qa.gd")
func _initialize()->void:
	var n:=Node.new()
	var r: WeakRef = weakref(n)
	assert(not Q.released([r]))
	n.free()
	assert(Q.released([r]))
	assert(not Q.released([{}]))
	quit()
