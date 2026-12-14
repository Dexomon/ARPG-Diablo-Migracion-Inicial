extends SceneTree
const F=preload("res://scripts/presentation_v2/v2_rift_wave_feedback/feedback.gd")
func _initialize()->void:
	var f:=F.new()
	var s={"version":"edran-rift-1","context":{"activityType":"rift","runId":"r"},"state":"active","reason":"","progressUnits":0,"guardianReady":false,"guardianId":"","remainingMs":0,"elapsedMs":0,"registered":[{"id":"wave/1/0","guardian":false,"defeated":false},{"id":"wave/1/1","guardian":false,"defeated":false}],"remaining":2,"exitUnlocked":false,"rewardEnabled":false}
	assert(f.consume(s,true,[]).is_empty())
	assert(f.consume(s,true,["wave/1/0"]).size()==1)
	assert(f.consume(s,true,["wave/1/1"]).is_empty())
	s.state="failed";s.reason="abandon";s.remaining=0
	assert(f.consume(s,true,[]).size()==1)
	assert(f.consume(s,true,[]).is_empty())
	f.clear()
	assert(f.consume(s,true,[]).size()==1)
	quit()
