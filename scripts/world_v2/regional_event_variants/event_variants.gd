extends RefCounted
const Data = preload("event_data.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Regional = preload("res://scripts/regional_activity_content/catalog.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
const FAMILIES := ["rescue","defense","research","escort","ambush"]

static func validate_catalog() -> bool:
	var seen := {}
	for row in Data.DATA:
		var region := World.get_region(row.zoneId)
		var site := Sites.get_site(row.siteId)
		var template := Regional.get_template(row.templateId)
		if region.is_empty() or site.is_empty() or template.is_empty() or seen.has(row.zoneId):
			return false
		if site.zoneId != row.zoneId or site.kind != template.siteKind or row.family not in FAMILIES:
			return false
		if row.phases.size() != 3 or row.phases.back() != "report" or row.runtimeEnabled:
			return false
		seen[row.zoneId] = true
	return seen.size() == 35

## Input layout is the existing candidate DTO, not a runtime scene.
## Only sites explicitly allowed by the caller may be proposed.
static func project(layout: Dictionary, accessible_site_ids: Array, supported_families: Array) -> Dictionary:
	if not Rules.integer(layout.get("seed"),0,Rules.MAX_SEED) or layout.get("version") != "edran-world-v2-layout-1":
		return {}
	if typeof(layout.get("zoneId")) != TYPE_STRING or typeof(layout.get("sites")) != TYPE_ARRAY:
		return {}
	if accessible_site_ids.size() > 12 or supported_families.size() > 5:
		return {}
	var seen := {}
	for family in supported_families:
		if family not in FAMILIES or seen.has(family):
			return {}
		seen[family] = true
	seen.clear()
	for id in accessible_site_ids:
		if typeof(id) != TYPE_STRING or seen.has(id) or Sites.get_site(id).get("zoneId","") != layout.zoneId:
			return {}
		seen[id] = true
	for row in Data.DATA:
		if row.zoneId != layout.zoneId or row.siteId not in accessible_site_ids or row.family not in supported_families:
			continue
		var matches: Array = []
		for site in layout.sites:
			if typeof(site) != TYPE_DICTIONARY:
				return {}
			if site.get("siteId") == row.siteId:
				matches.append(site)
		if matches.size() != 1:
			return {}
		var cell: Dictionary = matches[0]
		if not Rules.integer(layout.get("width"),3,512) or not Rules.integer(layout.get("height"),3,512):
			return {}
		if not Rules.integer(cell.get("x"),1,layout.width-2) or not Rules.integer(cell.get("y"),1,layout.height-2):
			return {}
		if typeof(layout.get("tiles")) != TYPE_ARRAY or layout.tiles.size() != layout.height or typeof(layout.tiles[cell.y]) != TYPE_ARRAY or layout.tiles[cell.y].size() != layout.width or layout.tiles[cell.y][cell.x] != 0:
			return {}
		var result: Dictionary = row.duplicate(true)
		result["seed"] = layout.seed
		result["cell"] = {"x":cell.x,"y":cell.y}
		result["variantIndex"] = (layout.seed + layout.width + layout.height) % 3
		result["requiresAuthority"] = true
		result["status"] = "proposal"
		return result
	return {}
