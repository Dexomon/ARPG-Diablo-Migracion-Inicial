extends SceneTree
const V=preload("res://scripts/presentation_v2/v2_rebirth_preview/preview.gd")
func _initialize()->void:
	var a={"characterId":"demo","cls":"monje","revision":1,"level":70,"paragonRank":100,"rebirthCount":0,"ruleset":"legacy-v43"}
	var q=V.project(a,a.duplicate(true),true)
	assert(q.allowed and q.reset.paragonRank==0 and q.benefits.rebirthCount==1)
	assert(V.project(a,a,false).is_empty())
	a.level=69
	assert(not V.project(a,a,true).allowed)
	quit()
