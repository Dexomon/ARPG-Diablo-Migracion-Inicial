extends SceneTree
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Variation = preload("res://scripts/world_v2/terrain_variation/terrain_variation.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize()->void:
	for region in World.list_regions():
		for seed in range(30):
			var m := Fixture.layout(region.id,seed,region.actIndex*14+1+seed%14,seed%4)
			if m.is_empty():
				quit(1)
				return
			var before := m.duplicate(true)
			var v := Variation.project(m,seed)
			if v.is_empty() or v.metrics.newFootprintCells!=0 or v.physicalChanges or m!=before or not Variation.validate(m,v):
				quit(1)
				return
			if not Variation.project(m,-1).is_empty():
				quit(1)
				return
			v.metrics.newFootprintCells=1
			if Variation.validate(m,v):
				quit(1)
				return
	print("058B candidate smoke OK")
	quit(0)
