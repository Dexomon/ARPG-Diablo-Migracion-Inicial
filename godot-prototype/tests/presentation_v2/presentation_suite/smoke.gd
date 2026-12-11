extends SceneTree
const Suite=preload("res://tools/feedback_qa/presentation_suite_v2/suite_runner.gd")
func _initialize()->void: call_deferred("run")
func run()->void:
	var suite:=Suite.new()
	root.add_child(suite)
	var report:Dictionary=await suite.run_suite(false)
	suite.free()
	print("PRESENTATION_SUITE_SMOKE ",report.get("checks",0)," checks; failures: ",report.get("failures",[]))
	quit(0 if report.get("valid",false) else 1)
