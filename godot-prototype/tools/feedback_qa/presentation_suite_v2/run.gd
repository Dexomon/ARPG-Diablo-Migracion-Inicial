extends SceneTree
const Suite=preload("res://tools/feedback_qa/presentation_suite_v2/suite_runner.gd")
const Report=preload("res://scripts/feedback_qa/report.gd")
func _initialize()->void: call_deferred("run")
func run()->void:
	var runner:=Suite.new()
	root.add_child(runner)
	var full:bool="--full" in OS.get_cmdline_user_args()
	var report:Dictionary=await runner.run_suite(full)
	runner.free()
	var meta:=Report.metadata()
	meta["scope"]="isolated presentation QA; no live game/AI/save; no GPU timing"
	meta["full"]=full
	var directory:="user://feedback_qa"
	var exported:=false
	if DirAccess.make_dir_recursive_absolute(directory)==OK:
		var file:=FileAccess.open(directory+"/edran-presentation-suite-v2.json",FileAccess.WRITE)
		if file!=null:
			file.store_string(JSON.stringify({"metadata":meta,"report":report},"\t"))
			file.close()
			exported=true
	if not report.get("scenarios",[]).is_empty():
		exported=Report.export_reports("edran-presentation-suite-metrics-v2",meta,report.scenarios) and exported
	print("PRESENTATION_SUITE valid=",report.get("valid",false)," checks=",report.get("checks",0)," failures=",report.get("failures",[])," exported=",exported)
	quit(0 if report.get("valid",false) and exported else 1)
