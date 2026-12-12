extends SceneTree
const P=preload("res://scripts/presentation_v2/v2_secret_poi_presentation/secret.gd")
func _initialize()->void:
	var h={"variantId":"test","clue":"Marca antigua"}
	var d={"variantId":"test","point":{"x":2,"y":5},"route":[1,2]}
	var e={"confirmed":true,"accessConfirmed":true,"clueConfirmed":true,"variantId":"test"}
	var p=P.project(e,h,d)
	assert(p.state=="clue" and not p.has("point") and not p.has("route"))
	e["discoveryConfirmed"]=true;e["visible"]=true
	p=P.project(e,h,d)
	assert(p.point==Vector2i(2,5) and not p.has("route"))
	e["accessConfirmed"]=false
	assert(P.project(e,h,d).is_empty())
	quit()
