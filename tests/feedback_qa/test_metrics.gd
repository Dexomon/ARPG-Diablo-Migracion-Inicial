extends SceneTree
const M=preload("res://scripts/feedback_qa/metrics.gd")
const S=preload("res://scripts/feedback_qa/scenarios.gd")
const R=preload("res://scripts/feedback_qa/report.gd")
var checks:=0
var failures:=0
func check(ok:bool,reason:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(reason)
func _initialize()->void: call_deferred("run")
func row(ms:float)->Dictionary:
	return {"frameMs":ms,"workMs":ms*.5,"memoryBytes":1,"objects":2,"nodes":3,"resources":4,"voices":5,"ambientActive":2,"effects":6,"particles":0,"effectNodes":96,"drawCalls":null}
func run()->void:
	var m:=M.new()
	check(m.summary().frameMs.median==null,"empty")
	check(not m.record({}),"missing")
	check(not m.record(row(NAN)),"nonfinite")
	var bad:=row(1)
	bad.nodes=-2
	check(not m.record(bad),"negative")
	for i in range(1,101): check(m.record(row(i)),"record")
	var summary:=m.summary()
	check(summary.frameMs.median==50 and summary.frameMs.p95==95 and summary.frameMs.p99==99,"nearest rank")
	check(summary.drawCalls.max==null,"unmeasured")
	check(summary.rejected==3,"reject counter")
	var copy:=m.rows()
	copy[0].frameMs=9999
	check(m.rows()[0].frameMs==1.0,"defensive copy")
	for count in S.LEVELS:
		var a:=S.make(count)
		var b:=S.make(count)
		check(a==b and a.size()==180,"seed")
		for e in a:
			check(e.actor>=0 and e.actor<count and e.position.is_finite() and not S.World.get_zone(e.zoneId).is_empty(),"fixture valid")
	check(S.make(0).is_empty() and S.make(20,-1).is_empty(),"reject scenarios")
	check(not R.export_reports("../escape",R.metadata(),[]),"unsafe path")
	check(not R.export_reports("test-invalid",R.metadata(),[]),"empty")
	check(not R.export_reports("test-invalid",R.metadata(),[{"actorCount":20,"samples":[{}]}]),"invalid row")
	check(R.export_reports("test-metrics",R.metadata(),[{"actorCount":20,"samples":m.rows()}]),"export")
	var text:=FileAccess.get_file_as_string("user://feedback_qa/test-metrics.json")
	var parsed=JSON.parse_string(text)
	check(parsed is Dictionary and parsed.metadata.schema==R.SCHEMA and parsed.scenarios[0].samples.size()==100,"json")
	var csv:=FileAccess.open("user://feedback_qa/test-metrics.csv",FileAccess.READ)
	check(csv!=null and csv.get_csv_line().size()==14,"csv header")
	m.clear()
	check(m.summary().samples==0 and m.summary().rejected==0,"clear")
	for i in range(M.MAX_SAMPLES): m.record(row(1))
	check(not m.record(row(1)) and m.summary().samples==M.MAX_SAMPLES,"bounded")
	print("METRICS ",checks-failures,"/",checks)
	quit(1 if failures else 0)
