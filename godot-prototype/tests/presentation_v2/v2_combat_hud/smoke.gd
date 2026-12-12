extends SceneTree
const HUD=preload("res://scripts/presentation_v2/v2_combat_hud/projection.gd")
const Catalog=preload("res://scripts/abilities/catalog.gd")
func _initialize()->void:
	var failures:=0
	for cls in ["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]:
		var rows:Array=[]
		for skill in Catalog.for_class(cls):
			rows.append({"slot":rows.size()+1,"name":skill.name,"cost":skill.cost,"remaining":0.0,"resourceReady":true})
		var s:={"confirmed":true,"class":cls,"level":1,"hp":100,"hpMax":100,"resource":100.0,"resourceMax":100.0,"stamina":100.0,"staminaMax":100.0,"skills":rows,"population":{"active":2,"dormant":1,"pending":4,"dead":0}}
		var result:=HUD.project(s)
		if result.is_empty() or result.skills.size()!=2 or not result.target.is_empty():failures+=1
		s.skills.append({"slot":3})
		if not HUD.project(s).is_empty():failures+=1
		for dim in [Vector2(1280,720),Vector2(1920,1080),Vector2(2560,1440)]:
			if HUD.placement(dim,90.0).is_empty():failures+=1
	quit(1 if failures else 0)
