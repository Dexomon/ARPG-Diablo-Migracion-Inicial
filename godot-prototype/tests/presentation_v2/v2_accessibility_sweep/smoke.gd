extends SceneTree
const A=preload("res://scripts/presentation_v2/v2_accessibility_sweep/sweep.gd")
func _initialize()->void:
	for size in A.TARGETS:
		for scale in [1.0,1.25,1.5]:
			var p=A.proposal(size,scale,true)
			assert(p.fontMinimum>=14 and p.targetMinimum>=44 and not p.blink and not p.animateDecorative)
	assert(A.contrast(Color("#f3e9d1"),Color("#171921"))>=4.5)
	assert(absf(A.contrast(Color.WHITE,Color.BLACK)-21.0)<.01)
	var c:=Control.new();root.add_child(c)
	var b:=Button.new();b.focus_mode=Control.FOCUS_NONE;b.size=Vector2(10,10);c.add_child(b)
	var report=A.inspect(c)
	assert(report.unfocusable.size()==1 and report.smallTargets.size()==1 and not report.keyboardTraversalVerified)
	c.free()
	quit()
