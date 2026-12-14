extends SceneTree
const D=preload("res://scripts/presentation_v2/v2_nested_frame_budget/driver.gd")
func _initialize()->void:
	var a={"scope":"region","zone":"f0","rewardEnabled":false}
	var b={"scope":"hub","zone":"hub/act-0","rewardEnabled":false}
	var report={"completed":true,"sampleCount":30}
	assert(not D.tag("region",a,a,report).is_empty())
	assert(D.tag("bad",a,b,report).is_empty())
	assert(D.tag("bad",a,a,{"completed":false,"sampleCount":0}).is_empty())
	quit()
