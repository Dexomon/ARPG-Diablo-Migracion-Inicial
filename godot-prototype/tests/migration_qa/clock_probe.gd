extends SceneTree
## Characterization probe: print observed policy without prescribing a permanent behavior.
const View = preload("../../scripts/activity_view/activity_view.gd")
var view := View.new()
var model := {}
var calls := 0
func _initialize()->void:
	run.call_deferred()
func run()->void:
	root.add_child(view)
	var ctx := {"activityType":"rift","cls":"guerrero","level":1,"difficultyIndex":0,"unlockedTorment":0,"highestRift":0,"tier":0,"stones":0,"seed":1,"runId":"r"}
	var row := {"context":ctx,"status":"offered","progress":0}
	model={"characterId":"demo","revision":1,"offers":[row],"receipts":[],"activeId":"","nowMs":0,"paused":false}
	view.configure(func():return model,func(_cmd):calls+=1;return true)
	view.toggle()
	view.choose(view.intent(row,"start"),"Fisura")
	model.nowMs=16
	view.submit()
	print("Clock-only change: callbacks=",calls," message=",view.detail.text)
	quit()
