extends SceneTree
const View = preload("../../scripts/activity_view/activity_view.gd")
var v := View.new()
var model := {}
var calls := 0
var failures := 0
func _initialize() -> void:
	run.call_deferred()
func act(_cmd:Dictionary)->bool:
	calls += 1
	v.submit()
	return true
func run()->void:
	root.add_child(v)
	for change in ["tick","deadline","backward","invalid","stones","receipt","profile","revision","pause","status","run","close","tier"]:
		var c := {"activityType":"extreme_rift","cls":"monje","level":70,"difficultyIndex":3,"unlockedTorment":0,"highestRift":0,"tier":1,"stones":1,"seed":1,"runId":"r"}
		var o := {"context":c,"progress":0,"status":"active","deadlineMs":20}
		model={"characterId":"p","revision":1,"offers":[o],"receipts":["activity-entry/r"],"activeId":"r","nowMs":10,"paused":false}
		v.configure(func():return model,act)
		if not v.panel.visible: v.toggle()
		v.choose(v.intent(o,"abandon"),"")
		match change:
			"tick":model.nowMs=19
			"deadline":model.nowMs=20
			"backward":model.nowMs=9
			"invalid":model.nowMs=null
			"stones":c.stones=2
			"receipt":model.receipts=[]
			"profile":model.characterId="b"
			"revision":model.revision=2
			"pause":model.paused=true
			"status":o.status="won"
			"run":c.runId="s"
			"close":v.toggle()
			"tier":c.tier=2
		var before := calls
		v.submit();v.submit()
		if calls-before != int(change=="tick"): failures+=1;push_error(change)
	print("confirmation failures=",failures);quit(int(failures!=0))
