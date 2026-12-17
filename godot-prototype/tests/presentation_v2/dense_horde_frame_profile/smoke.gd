extends SceneTree
const Profile=preload("res://scripts/presentation_v2/dense_horde_frame_profile/frame_profile.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var p:=Profile.new()
	var meta:={"mapId":"f0","seed":42,"routeId":"path-a","mode":"expedition","classId":"fixture","difficulty":0,"source":"base"}
	check(not p.begin_case(meta,PackedStringArray()),"no-save gate")
	check(p.begin_case(meta,PackedStringArray(["--no-save"])),"case accepted")
	check(p.report().frameWall.count==0 and not p.report().frameWall.has("p95Usec"),"no invented measurements")
	check(p.measure("activation",func():return 7)==7,"callback result")
	check(p.measure("invalid",func():return 9)==null,"unknown phase")
	for i in 5:
		p.measure("fx",func():return 0)
		p.mark_frame({"active":12+i,"bad":NAN})
		await process_frame
	var a:=p.report()
	check(a.frameWall.count==4 and a.frameWall.p99Usec>=a.frameWall.p50Usec,"real measured frame intervals")
	check(a.phaseCPUWall.fx.count==5 and a.phaseCPUWall.activation.count==1,"measured callbacks")
	check(a.peakCounters.active==16 and not a.peakCounters.has("bad"),"finite counters")
	check(a.environment.headless and not a.gpuMeasured,"headless not GPU")
	meta.source="dense"
	check(p.begin_case(meta,PackedStringArray(["--no-save"])),"reset case")
	for i in 5:
		p.mark_frame({"active":32})
		await process_frame
	var b:=p.report()
	check(Profile.compare(a,b).comparable,"matched workload")
	b.case.seed=43
	check(not Profile.compare(a,b).comparable,"different seed rejected")
	b.case.seed=42
	b.frameWall.count=3
	check(not Profile.compare(a,b).comparable,"unequal samples rejected")
	p.reset_frame_clock()
	p.mark_frame()
	check(p.report().frameWall.count==4,"reset avoids transition interval")
	check(Profile.counters({"active":3,"unknown":4},[],{"voices":2},{"controls":5})=={"active":3,"audio_voices":2,"ui_controls":5},"real counters only")
	print("GODOT-180D: %d/%d"%[checks-failures,checks])
	quit(1 if failures else 0)
