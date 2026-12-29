extends RefCounted
## Normal campaign selection. Unlike the explicit 106C lab, promotion requires
## a reviewed smoke on the actual variant and version. Never trust a save flag.
const Pilot = preload("res://scripts/integration_c/c105_forest.gd")
const Registry = preload("res://scripts/world_v2/dungeon_runtime_manifest/manifest.gd")
const Objectives = preload("res://scripts/world_v2/dungeon_objective_pool/objectives.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Rooms = preload("res://scripts/world_v2/dungeon_room_encounters.gd")
const Materials = preload("res://scripts/world_texture_presentation/world_materials.gd")
const Bridge = preload("res://scripts/integration/dungeon_scene_bridge.gd")
const SMOKED_VERSIONS := {}

static func _assets(biome: String) -> bool:
	for key in ["ground","stone"]:
		var surface := Materials.describe(key,biome)
		if surface.is_empty(): return false
		for path in [surface.path,Materials.ROOT+"normals/"+surface.id+".png"]:
			if not ResourceLoader.exists(path): return false
	return true

static func _row(row: Dictionary) -> Dictionary:
	var region := World.get_region(row.returnZone)
	if region.get("actIndex",-1) != row.act: return {}
	var hub := "hub/act-%d"%row.act
	if region.hubId != hub or World.get_hub(hub).is_empty(): return {}
	if World.route(hub,row.returnZone,0,row.act).is_empty(): return {}
	if World.route(row.returnZone,hub,0,row.act).is_empty(): return {}
	var story := Objectives.describe(row.variantId)
	var spec := Registry.Layouts.Variants.get_variant(row.variantId)
	if spec.is_empty() or story.is_empty(): return {}
	if spec.returnZone != row.returnZone or spec.activityId != row.activityId or spec.act != row.act: return {}
	var reason := ""
	if not story.supported:
		reason = "relic_protocol"
	elif not _assets(region.biome):
		reason = "missing_material"
	elif SMOKED_VERSIONS.get(row.variantId,"") != row.layoutVersion:
		reason = "native_smoke_pending"
	return row.merged({"name":spec.theme,"objective":story.kind,"biome":region.biome,
		"origin":hub,"reason":reason,"promoted":reason.is_empty()})

static func catalog() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	var doc := Registry.catalog()
	if not Registry.validate_catalog(doc): return result
	for source in doc.variants:
		var row := _row(source)
		if row.is_empty():
			result.clear()
			break
		result.append(row)
	return result

# The caller supplies the current, authorized hub. A proposed returnZone
# belongs to the atlas and never overrides the actual origin.
static func inspect(id: String, origin: String, seed: int, level: int, difficulty: int) -> Dictionary:
	if id.length()>64 or seed<0 or seed>4294967295 or difficulty<0 or difficulty>3 or level>70:
		return {}
	var doc := Registry.catalog()
	if doc.is_empty(): return {}
	for entry in doc.variants:
		if entry.variantId != id: continue
		var row := _row(entry)
		if row.is_empty() or row.origin != origin or level < row.minLevel: return {}
		var candidate := Registry.generate(id,seed,level,difficulty)
		var source := Registry.canonical(id,seed,level,difficulty)
		if source.is_empty(): return {}
		if not candidate.is_empty() and Pilot._compatible(source,candidate.layout,candidate.floorCount):
			var population := Rooms.project(candidate.base)
			if not population.is_empty() and population.returnZone == row.returnZone \
					and population.requiredDefeatIds == source.spawns.map(func(spawn): return spawn.id):
				return {"row":row,"candidate":candidate.layout,"population":population}
		row.promoted = false
		row.reason = "incompatible_projection"
		return {"row":row,"candidate":{},"population":{}}
	return {}

static func prepare(id: String, origin: String, seed: int, level: int, difficulty: int,
		run_id: String, battle) -> Dictionary:
	var report := inspect(id,origin,seed,level,difficulty)
	if report.is_empty() or battle == null: return {}
	var row: Dictionary = report.row
	var visit := Bridge.prepare(row.activityId,seed,level,difficulty,run_id,battle)
	if visit.is_empty(): return {}
	# The receipt ledger is canonical even when a reviewed view is authorized.
	return {"layout":report.candidate if row.promoted else visit.layout,
		"run":visit.run,"profiles":visit.profiles,"origin":origin,
		"variantId":id,"projected":row.promoted,"reason":row.reason}
