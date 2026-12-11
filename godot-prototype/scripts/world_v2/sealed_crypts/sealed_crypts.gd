extends RefCounted
const Data = preload("crypt_data.gd")
const Secret = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const Variants = preload("res://scripts/world_v2/dungeon_variants/dungeon_variants.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
## Evidence is confirmed externally; no key creation or consumption.
static func project(m: Dictionary, evidence: Dictionary, extra_reserved: Array)->Dictionary:
	for key in ["characterId","activeCharacterId","guardianId"]:
		if not Rules.ascii_id(evidence.get(key),80):
			return {}
	if evidence.characterId!=evidence.activeCharacterId or evidence.get("entryEligible")!=true:
		return {}
	for key in ["accessibleZones","discoveredSiteIds"]:
		if typeof(evidence.get(key))!=TYPE_ARRAY or evidence[key].size()>35:
			return {}
	var row: Dictionary={}
	for spec in Data.DATA:
		if spec.zoneId==m.get("zoneId"):
			row=spec
	if row.is_empty() or row.guardianId!=evidence.guardianId or evidence.get("guardianDefeatConfirmed")!=true:
		return {}
	if row.guardianZone not in evidence.accessibleZones or Ecology.guardian(row.guardianZone).get("creatureId")!=row.guardianId:
		return {}
	if not Rules.integer(m.get("level"),row.minLevel,70) or not Rules.integer(m.get("difficultyIndex"),0,3):
		return {}
	var approach:=Secret.project(m,evidence.accessibleZones,evidence.discoveredSiteIds,extra_reserved)
	if approach.is_empty() or approach.siteId!=row.siteId:
		return {}
	var regional_route:=World.route(row.guardianZone,row.zoneId,m.seed,row.act)
	if regional_route.is_empty():
		return {}
	for zone in regional_route:
		if zone not in evidence.accessibleZones:
			return {}
	var dungeon:=Variants.generate(row.variantId,m.seed,m.level,m.difficultyIndex)
	if dungeon.is_empty() or dungeon.returnZone!=row.zoneId:
		return {}
	return {"id":row.id,"zoneId":row.zoneId,"siteId":row.siteId,"guardianId":row.guardianId,"approach":approach.route,"returnApproach":approach.returnRoute,"regionalReference":regional_route,"dungeon":dungeon,"requiresAuthority":true,"travelAllowed":false,"runtimeEnabled":false}
