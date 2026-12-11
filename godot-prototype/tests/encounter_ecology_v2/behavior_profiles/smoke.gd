extends SceneTree
const Profiles = preload("res://scripts/encounter_ecology_v2/behavior_profiles/behavior_profiles.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize()->void:
	if not Profiles.validate_catalog():
		quit(1)
		return
	for region in World.list_regions():
		var m := Fixture.layout(region.id,17,region.actIndex*14+1,1)
		if m.is_empty():
			quit(1)
			return
		for pack in m.packs:
			var p := Profiles.project_pack(region.id,pack.members)
			if p.is_empty() or p.designWeight>p.maxDesignWeight or p.runtimeEnabled:
				quit(1)
				return
		if region.id.begins_with("l") and Profiles.guardian(region.id).is_empty():
			quit(1)
			return
		if not Profiles.project_pack(region.id,[]).is_empty():
			quit(1)
			return
	print("059B candidate smoke OK")
	quit(0)
