extends SceneTree
const H=preload("res://scripts/presentation_v2/v2_frame_budget_harness/harness.gd")
func _initialize()->void:
	var f={"completed":true,"sampleCount":30}
	var p={"active":15,"dormant":20,"pending":100,"dead":0,"total":135,"balanced":true,"rewardEnabled":false}
	assert(H.summarize(32,p,f,"real_population").actualExact==false)
	assert(H.summarize(32,{"meshCount":32},f,"synthetic_meshes").actualExact)
	p.total=136
	assert(H.summarize(32,p,f,"real_population").is_empty())
	quit()
