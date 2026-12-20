extends RefCounted
## A supplies the active context and two distinct, confirmed records. No
## position, route, reward, key or access token is part of the response.
const Rules = preload("res://scripts/activities/activity_rules.gd")
const Treasure = preload("res://scripts/world_v2/treasure_secret_routes/treasures.gd")
const Region = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const Forest = preload("res://scripts/world_v2/layout/forest_layout.gd")
const Ash = preload("res://scripts/world_v2/layout/acts_ii_v/act_ii_layout.gd")
const Frost = preload("res://scripts/world_v2/layout/acts_ii_v/act_iii_layout.gd")
const Citadel = preload("res://scripts/world_v2/layout/acts_ii_v/act_iv_layout.gd")
const Abyss = preload("res://scripts/world_v2/layout/acts_ii_v/act_v_layout.gd")
const VERSION := "edran-secret-inspection-1"
const BIND := ["characterId","visitId","mapId","scope","locationId","seed","level","difficultyIndex"]
const VISIT := ["receiptId","confirmed"]
const INSPECTION := ["receiptId","visitReceiptId","targetId","confirmed"]

static func _confirmed(ctx: Dictionary, visit: Dictionary, inspection: Dictionary) -> bool:
	if not Rules.shape(ctx,BIND) or not Rules.shape(visit,BIND+VISIT) or not Rules.shape(inspection,BIND+INSPECTION):
		return false
	for key in ["characterId","visitId","mapId","locationId"]:
		if not Rules.ascii_id(ctx[key],80):
			return false
	if not Rules.member(ctx.scope,["region","dungeon"]) or not Rules.integer(ctx.seed,0,Rules.MAX_SEED):
		return false
	if not Rules.integer(ctx.level,1,70) or not Rules.integer(ctx.difficultyIndex,0,3):
		return false
	for record in [visit,inspection]:
		if typeof(record.confirmed)!=TYPE_BOOL or not record.confirmed or not Rules.ascii_id(record.receiptId,96):
			return false
		for key in BIND:
			if typeof(record[key])!=typeof(ctx[key]) or record[key]!=ctx[key]:
				return false
	return Rules.ascii_id(inspection.targetId,96) and Rules.ascii_id(inspection.visitReceiptId,96) \
		and inspection.visitReceiptId==visit.receiptId and inspection.receiptId!=visit.receiptId

static func _map_matches(m: Dictionary, ctx: Dictionary) -> bool:
	for key in ["seed","level","difficultyIndex"]:
		if typeof(m.get(key))!=TYPE_INT or m[key]!=ctx[key]:
			return false
	return true

static func _result(ctx: Dictionary, inspection: Dictionary, text: String) -> Dictionary:
	return {"version":VERSION,"scope":ctx.scope,"locationId":ctx.locationId,"targetId":inspection.targetId,
		"clue":text,"requiresAuthority":true,"travelAllowed":false,"runtimeEnabled":false}

static func _canonical(m: Dictionary) -> bool:
	match Region.World.get_region(m.zoneId).get("actIndex"):
		0: return Forest.validate(m)
		1: return Ash.validate_act_ii(m)
		2: return Frost.validate_act_iii(m)
		3: return Citadel.validate_act_iv(m)
		4: return Abyss.validate_act_v(m)
	return false

## The map argument must be the active authority's map, not a supplied save.
static func regional(m: Dictionary, ctx: Dictionary, visit: Dictionary, inspection: Dictionary) -> Dictionary:
	if not _confirmed(ctx,visit,inspection) or ctx.scope!="region":
		return {}
	if not Region._valid_grid(m) or not _map_matches(m,ctx) or m.zoneId!=ctx.locationId or not _canonical(m):
		return {}
	var matches := 0
	for site in m.sites:
		if typeof(site)!=TYPE_DICTIONARY or typeof(site.get("siteId"))!=TYPE_STRING:
			return {}
		if site.siteId==inspection.targetId:
			if not Region._floor(m,Region._cell(m,site)):
				return {}
			matches += 1
	if matches!=1:
		return {}
	for row in Region.Data.DATA:
		if row.zoneId==m.zoneId and row.siteId==inspection.targetId:
			return _result(ctx,inspection,row.clue)
	return {}

## 112B consumes an intact 090B candidate. Only request its clue, never
## its separate projection of a hidden room or a treasure source.
static func dungeon(candidate: Dictionary, ctx: Dictionary, visit: Dictionary, inspection: Dictionary) -> Dictionary:
	if not _confirmed(ctx,visit,inspection) or ctx.scope!="dungeon":
		return {}
	if candidate.get("variantId")!=ctx.locationId or inspection.targetId!="clue/"+ctx.locationId:
		return {}
	if typeof(candidate.get("layout"))!=TYPE_DICTIONARY or not _map_matches(candidate.layout,ctx):
		return {}
	var evidence := {"characterId":ctx.characterId,"activeCharacterId":ctx.characterId,
		"variantId":ctx.locationId,"seed":ctx.seed,"level":ctx.level,"difficultyIndex":ctx.difficultyIndex,
		"accessConfirmed":true,"clueConfirmed":true,"discoveryConfirmed":false}
	var hint := Treasure.clue(candidate,evidence)
	if hint.is_empty():
		return {}
	return _result(ctx,inspection,hint.clue)
