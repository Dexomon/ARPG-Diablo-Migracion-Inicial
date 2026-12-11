extends SceneTree
const Report=preload("res://scripts/integration/expedition_report.gd")
var failures:=0
var checks:=0
func check(ok: bool,label: String) -> void:
	checks+=1
	if not ok: failures+=1; push_error(label)
func _initialize() -> void:
	var r:=Report.new()
	check(r.configure("run:test","crypt",2,0,1),"configure")
	check(not r.configure("other","crypt",2,0,1),"one run")
	var run: Dictionary={"runId":"run:test","layout":{"activityId":"crypt"},"defeatedSpawnIds":["a"],"pendingSpawnIds":["b"],"completed":false,"exitUnlocked":false}
	r.advance(3.5)
	check(r.record_income("run:test/a",{"gold":15,"metal":1}) and not r.record_income("run:test/a",{"gold":15}),"dedup income")
	check(not r.record_income("other/a",{"gold":15}) and not r.record_income("run:test/b",{"gold":-1}),"invalid income")
	check(r.record_xp("run:test/a",2.5) and not r.record_xp("run:test/a",2.5),"dedup xp")
	check(r.record_pickup("piece") and not r.record_pickup("piece"),"dedup pickup")
	var live:=r.live(run,1)
	check(live.gold==15 and live.xp==2.5 and live.collected==1 and live.defeated==1 and live.elapsedSeconds==3.5,"live totals")
	live.gold=9999
	check(r.live(run,1).gold==15,"defensive copy")
	check(r.finish(run,"completed",1).is_empty(),"incomplete can't win")
	run.defeatedSpawnIds.append("b")
	run.pendingSpawnIds.clear()
	run.completed=true
	var frozen:=r.finish(run,"completed",2)
	check(frozen.status=="completed" and frozen.endLevel==2 and frozen.defeated==2 and not frozen.completionBonus,"real completion")
	check(not r.record_income("run:test/b",{"gold":100}) and r.finish(run,"completed",2).is_empty(),"closed report never reopens")
	r.advance(100.0)
	check(r.live(run,2)==frozen,"frozen report")
	print("EXPEDITION_REPORT: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
