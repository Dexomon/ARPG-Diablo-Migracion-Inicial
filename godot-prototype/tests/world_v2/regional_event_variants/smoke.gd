extends SceneTree
const Events = preload("res://scripts/world_v2/regional_event_variants/event_variants.gd")
const Data = preload("res://scripts/world_v2/regional_event_variants/event_data.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize() -> void:
	var errors := 0
	if not Events.validate_catalog():
		errors += 1
	for row in Data.DATA:
		var act: int = World.get_region(row.zoneId).actIndex
		for seed in range(30):
			var layout := Fixture.layout(row.zoneId,seed,act*14+1+seed%14,seed%4)
			var result := Events.project(layout,[row.siteId],[row.family])
			if result.is_empty() or result != Events.project(layout,[row.siteId],[row.family]) or not Events.project(layout,[],[row.family]).is_empty():
				errors += 1
	print("063B errors=",errors)
	quit(0 if errors == 0 else 1)
