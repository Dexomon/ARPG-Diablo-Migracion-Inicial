extends SceneTree
const Case=preload("res://scripts/presentation_v2/pickup_stress/stress_case.gd")
func _initialize()->void: call_deferred("run")
func run()->void:
	var runner:=Case.new()
	root.add_child(runner)
	var ok:=true
	for i in range(4):
		var report:Dictionary=await runner.run_case(Case.COUNTS[i],Case.POPULATIONS[i],true,12)
		ok=ok and report.get("valid",false) and report.get("samples",[]).size()==12
	runner.free()
	quit(0 if ok else 1)
