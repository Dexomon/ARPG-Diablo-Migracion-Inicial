extends RefCounted
## Projection layer only: canonical B spawns remain unchanged.
const Catalog = preload("res://scripts/region_core/region_catalog.gd")
const Validator = preload("res://scripts/region_core/region_validator.gd")

static func tile_size(zone_id: String) -> float:
	return 9.0 if Catalog.get_region(zone_id).get("kind","") == "field" else 6.0

static func compose(layout: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not Validator.validate(layout): return result
	var spacing := tile_size(layout.zoneId)*.27
	var wings := 2 if tile_size(layout.zoneId) == 9.0 else 1
	for spawn in layout.spawns:
		var member: Dictionary = spawn.duplicate(true)
		member.merge({"baseId":spawn.id,"offsetX":0.0,"offsetZ":0.0})
		result.append(member)
		if spawn.archetype == "jefe": continue
		for i in range(wings):
			var companion := member.duplicate(true)
			companion.id = "%s/wing/%d" % [spawn.id,i+1]
			companion.offsetX = spacing if i == 0 else -spacing
			companion.offsetZ = spacing if i == 0 else -spacing
			result.append(companion)
	return result
