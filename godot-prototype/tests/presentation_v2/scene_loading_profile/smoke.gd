extends SceneTree
const Profile=preload("res://scripts/presentation_v2/scene_loading_profile/scene_profiler.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var p:=Profile.new()
	check(not p.start({"zone":"f0","seed":42},PackedStringArray()),"flag")
	for act in 5:
		for i in 3:
			check(p.start({"zone":"f%d"%act,"seed":42,"fixture":true},PackedStringArray(["--no-save"])),"valid case")
			var scene:Variant=p.measure("resource_load",func():return ResourceLoader.load("res://tests/presentation_v2/scene_loading_profile/fixture.tscn","PackedScene",ResourceLoader.CACHE_MODE_REUSE))
			var node:Node=p.measure("instantiate",func():return scene.instantiate())
			p.measure("attach_ready",func():root.add_child(node))
			var counts:=Profile.census(node)
			check(counts=={"nodes":5,"meshInstances":1,"multiMeshes":0,"label3D":1,"audioPlayers":1,"controls":1,"particles":0},"actual scene census")
			check(p.measure("first_action",func():return false)==false,"rejected recorded")
			p.measure("teardown",func():node.queue_free())
			await process_frame
			check(p.finish(counts,{"fixture":true}),"finish")
	var report:=p.report()
	check(report.rows.size()==15 and report.byZone.size()==5,"15 fixture workloads")
	for zone in report.byZone:
		check(report.byZone[zone].resource_load.count==3 and report.byZone[zone].resource_load.p95Usec>=report.byZone[zone].resource_load.p50Usec,"actual timing")
		check(not report.byZone[zone].has("first_action"),"rejected action not accepted timing")
	check(not report.gpuMeasured and not report.importMeasured,"honest measurement")
	print("D172_FIXTURE_TIMES ",JSON.stringify(report.byZone))
	print("GODOT-172D: %d/%d"%[checks-failures,checks])
	quit(1 if failures else 0)
