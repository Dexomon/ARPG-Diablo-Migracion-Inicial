extends SceneTree
const P=preload("res://scripts/presentation_v2/v2_endgame_map_view/map.gd")
func _initialize()->void:
	var e={"confirmed":true,"planId":"expedition-v2/cenizas/contract","visibleZones":["f1"],"accessConfirmed":false,"returnConfirmed":false,"difficultyIndex":0,"confirmedMutatorIds":["mutator-v2/contract/single-survey"]}
	var p=P.project(e)
	assert(p.route[0]=="f1" and p.route[1]=="No descubierto" and p.returnRoute.is_empty())
	assert(p.mutators.size()==1)
	e.confirmed=false
	assert(P.project(e).is_empty())
	quit()
