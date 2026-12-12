extends SceneTree
const P=preload("res://scripts/presentation_v2/v2_contextual_controls/controls.gd")
const Inputs=preload("res://scripts/input_actions.gd")
func _initialize()->void:
	Inputs.configure()
	var region:=P.project("region",["move","attack","skill1","skill2","map","interact","start_extreme"],"Viajar")
	assert(region.size()==6 and region.any(func(r):return r.id=="interact") and not region.any(func(r):return r.id=="start_extreme"))
	assert(P.project("region",["interact"],"").is_empty())
	var hub:=P.project("hub",["start_rift","start_extreme"])
	assert(hub.size()==2 and hub[0].binding=="Botón")
	var nested:=P.project("rift",["map","skill1","skill2","skill3"])
	assert(nested.size()==2)
	assert(P.project("contracts",["close","attack"]).size()==1)
	quit()
