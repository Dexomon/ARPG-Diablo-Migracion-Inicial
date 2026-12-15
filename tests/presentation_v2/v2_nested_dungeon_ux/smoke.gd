extends SceneTree
const P=preload("res://scripts/presentation_v2/v2_nested_dungeon_ux/projection.gd")
func _initialize()->void:
	var s={"runId":"r","layout":{"activityId":"crypt","spawns":[{"id":"a"}]},"pendingSpawnIds":["a"],"defeatedSpawnIds":[],"remaining":1,"exitUnlocked":false,"completed":false,"rewardEnabled":false}
	assert(P.project(s,"r","locked",true).remaining==1)
	assert(P.project(s,"r","complete",true).is_empty())
	s.pendingSpawnIds=[];s.defeatedSpawnIds=["a"];s.remaining=0;s.exitUnlocked=true
	assert(P.project(s,"r","complete",true).caption.begins_with("E"))
	assert(not P.project(s,"r","complete",false).caption.begins_with("E"))
	s.completed=true;s.exitUnlocked=false
	assert(P.project(s,"r","",true).completed)
	assert(P.project(s,"other","",true).is_empty())
	quit()
