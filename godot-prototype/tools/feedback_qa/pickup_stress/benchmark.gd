extends SceneTree
const Case=preload("res://scripts/presentation_v2/pickup_stress/stress_case.gd")
const Report=preload("res://scripts/feedback_qa/report.gd")
func _initialize()->void: call_deferred("run")
func run()->void:
	var runner:=Case.new()
	root.add_child(runner)
	var results:Array=[]
	var ok:=true
	for count in Case.COUNTS:
		for population in Case.POPULATIONS:
			for stable in [false,true]:
				var report:Dictionary=await runner.run_case(count,population,stable,120)
				results.append(report)
				ok=ok and report.get("valid",false)
				print("PICKUP_QA ",count," ",population," stable=",stable," ",report.get("summary",{}).get("frameMs",{}))
	runner.free()
	var meta:=Report.metadata()
	meta["scope"]="isolated pickups/creature previews/feedback; audio simulation; culling differs, not equal rendered workload"
	var exported:=Report.export_reports("edran-pickup-stress-v2",meta,results)
	print("PICKUP_QA_VALID ",ok," export ",exported)
	quit(0 if ok and exported else 1)
