extends SceneTree
const V=preload("res://scripts/presentation_v2/v2_rift_progress_view/progress.gd")
func _initialize()->void:
	var s={"version":"edran-rift-1","context":{"activityType":"rift"},"progressUnits":25,"guardianReady":false,"guardianId":"","state":"active","reason":"","remainingMs":0,"elapsedMs":500}
	assert(V.project(s,true).timerMs==null)
	s.context.activityType="extreme_rift";s.remainingMs=900
	assert(V.project(s,true).timerMs==900)
	s.progressUnits=1001
	assert(V.project(s,true).is_empty())
	quit()
