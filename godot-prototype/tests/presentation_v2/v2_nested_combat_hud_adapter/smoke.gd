extends SceneTree
const A=preload("res://scripts/presentation_v2/v2_nested_combat_hud_adapter/adapter.gd")
func _initialize()->void:
	var p={"hp":50,"hpMax":100,"resource":40.0,"resourceMax":100.0,"stamina":100.0,"staminaMax":100.0,"level":5,"class":"guerrero","skills":[{"slot":1,"name":"Uno","cost":10.0,"remaining":0.0,"ready":true},{"slot":2,"name":"Dos","cost":20.0,"remaining":3.0,"ready":false}]}
	var q:=A.project_nested("dungeon",p,{"remaining":2,"caption":"Salida sellada"})
	assert(not q.is_empty() and q.skills.size()==2 and not q.has("population"))
	assert(A.project_nested("region",p,{"remaining":2}).is_empty())
	p.skills.append({"slot":3})
	assert(A.project_nested("rift",p,{"remaining":2}).is_empty())
	quit()
