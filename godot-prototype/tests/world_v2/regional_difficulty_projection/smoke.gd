extends SceneTree
const DifficultyProjection = preload("res://scripts/world_v2/regional_difficulty_projection/difficulty_projection.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize()->void:
	for z in World.list_regions():
		var level:int=z.actIndex*14+1
		var m:=Fixture.layout(z.id,42,level,0)
		for d in range(24):
			var p:=DifficultyProjection.request(m,70,d)
			if p.is_empty() or p.geometryDifficultyIndex!=0 or p.combatDifficultyIndex!=d or p.runtimeEnabled:
				quit(1)
				return
			if not DifficultyProjection.bind(m,70,d,{}).is_empty():
				quit(1)
				return
		if not DifficultyProjection.request(m,69,23).is_empty() or not DifficultyProjection.request(m,70,24).is_empty():
			quit(1)
			return
	print("097B candidate smoke OK")
	quit(0)
