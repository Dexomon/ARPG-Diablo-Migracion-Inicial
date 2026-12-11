extends RefCounted
## Candidate bridge-shaped DTO, deliberately NOT a v1 RegionLayout.
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Legacy = preload("res://scripts/world_core/world_catalog.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
const VERSION := "edran-region-v2-adapter-1"
const MAX_MEMBERS := 4096

static func _error(reason: String)->Dictionary:
	return {"ok":false,"reason":reason,"runtimeEnabled":false}

static func _point(p: Dictionary)->Dictionary:
	return {"x":p.x,"y":p.y}

static func _append_member(m: Dictionary, row: Dictionary, canonical: Dictionary, spawns: Array, members: Array, creatures: Dictionary, occupied: Dictionary)->bool:
	if not Rules.ascii_id(row.get("id"),128) or creatures.has(row.id) or not Rules.integer(row.get("x"),1,m.width-2) or not Rules.integer(row.get("y"),1,m.height-2) or m.tiles[row.y][row.x]!=0:
		return false
	var cell:=Vector2i(row.x,row.y)
	if occupied.has(cell) or canonical.is_empty() or canonical.id!=row.creatureId or row.archetype not in canonical.archetypes or canonical.role!=row.role:
		return false
	occupied[cell]=true
	var spawn: Dictionary={"id":row.id,"x":row.x,"y":row.y,"archetype":row.archetype,"level":m.level}
	spawns.append(spawn)
	var member:=spawn.duplicate(true)
	member.merge({"baseId":row.id,"offsetX":0.0,"offsetZ":0.0})
	members.append(member)
	creatures[row.id]={"spawnId":row.id,"creatureId":canonical.id,"role":canonical.role,"modelKey":canonical.modelKey,"patternId":canonical.patternId,"tint":canonical.tint,"archetype":row.archetype,"level":m.level}
	return true

## No quote, permission, battle call or state change. Caller supplies from_zone
## as a confirmed reference; empty means fresh expedition entrance, not travel.
static func project(m: Dictionary, from_zone: String)->Dictionary:
	if m.get("version")!="edran-world-v2-layout-1" or typeof(m.get("zoneId"))!=TYPE_STRING:
		return _error("version_or_zone")
	var region:=Regions.get_region(m.zoneId)
	if region.is_empty() or not Rules.integer(m.get("seed"),0,Rules.MAX_SEED) or not Rules.integer(m.get("level"),region.minLevel,region.maxLevel) or not Rules.integer(m.get("difficultyIndex"),0,3):
		return _error("context")
	if not Rules.integer(m.get("width"),3,512) or not Rules.integer(m.get("height"),3,512):
		return _error("bounds")
	var canonical:=Fixture.layout(m.zoneId,m.seed,m.level,m.difficultyIndex)
	if canonical.is_empty() or canonical!=m:
		return _error("canonical_layout")
	var audit:=Fixture.audit(m)
	if not audit.get("valid",false):
		return _error("layout_audit")
	if m.metrics.memberCount+int(not m.guardian.is_empty())>MAX_MEMBERS:
		return _error("member_cap")
	var gates: Array[Dictionary]=[]
	var mapping: Array[Dictionary]=[]
	var arrival: Dictionary=_point(m.entrance) if from_zone.is_empty() else {}
	var occupied: Dictionary={Vector2i(m.entrance.x,m.entrance.y):true}
	for g in m.gates:
		var ref:=World.gate(m.zoneId,g.toZone)
		var back:=World.gate(g.toZone,m.zoneId)
		if ref.is_empty() or back.is_empty() or ref.id!=g.gateId or back.id!=g.returnGateId:
			return _error("reciprocal_gate")
		var cell:=Vector2i(g.x,g.y)
		if occupied.has(cell):
			return _error("gate_overlap")
		occupied[cell]=true
		gates.append({"gateId":g.gateId,"toZone":g.toZone,"x":g.x,"y":g.y})
		var legacy:=Legacy.get_gate(m.zoneId,g.toZone)
		mapping.append({"candidateGateId":g.gateId,"returnGateId":g.returnGateId,"legacyGateId":legacy.get("id",""),"legacyReturnGateId":legacy.get("returnGateId",""),"toZone":g.toZone})
		if from_zone==g.toZone:
			arrival=_point(g)
	if arrival.is_empty():
		return _error("arrival")
	var site_placements: Array[Dictionary]=[]
	for s in m.sites:
		var site:=Sites.get_site(s.siteId)
		var cell:=Vector2i(s.x,s.y)
		if site.get("zoneId","")!=m.zoneId or occupied.has(cell):
			return _error("site")
		occupied[cell]=true
		site_placements.append({"siteId":s.siteId,"kind":site.kind,"x":s.x,"y":s.y})
	var waypoint_cell:=Vector2i(m.waypoint.x,m.waypoint.y)
	if occupied.has(waypoint_cell):
		return _error("waypoint")
	occupied[waypoint_cell]=true
	var spawns: Array[Dictionary]=[]
	var members: Array[Dictionary]=[]
	var creatures: Dictionary={}
	var pools: Dictionary={}
	var legacy_pools: Dictionary={}
	var roster_expanded:=0
	for p in m.packs:
		for row in p.members:
			if row.archetype=="jefe" or row.level!=m.level:
				return _error("member_profile")
			if not pools.has(row.archetype):
				var legal: Dictionary={}
				for v in Ecology.roster(m.zoneId,row.archetype):
					legal[v.creatureId]=v
				pools[row.archetype]=legal
				var old: Dictionary={}
				for v in Creatures.list_for_zone(m.zoneId,row.archetype):
					old[v.id]=true
				legacy_pools[row.archetype]=old
			var v: Dictionary=pools[row.archetype].get(row.creatureId,{})
			if v.is_empty() or v.familyKey!=row.familyKey or not _append_member(m,row,Creatures.get_creature(row.creatureId),spawns,members,creatures,occupied):
				return _error("member_roster")
			if not legacy_pools[row.archetype].has(row.creatureId):
				roster_expanded+=1
	if not m.guardian.is_empty():
		var guardian:=Ecology.guardian(m.zoneId)
		if guardian.get("creatureId","")!=m.guardian.creatureId or "jefe" not in region.enemyArchetypes:
			return _error("guardian")
		var row: Dictionary=m.guardian.duplicate(true)
		row.merge({"id":"guardian-v2/"+m.zoneId,"archetype":"jefe","role":guardian.role})
		if not _append_member(m,row,Creatures.get_creature(row.creatureId),spawns,members,creatures,occupied):
			return _error("guardian_roster")
	if spawns.size()!=m.metrics.memberCount+int(not m.guardian.is_empty()):
		return _error("member_count")
	# Existing props are decorative/obstacle semantics, not equivalent to POIs.
	# No invented prop cells; sites and waypoint are separate canonical placements.
	var projected_layout: Dictionary={"version":VERSION,"zoneId":m.zoneId,"seed":m.seed,"level":m.level,"difficultyIndex":m.difficultyIndex,"width":m.width,"height":m.height,"tiles":m.tiles.duplicate(true),"entrance":_point(m.entrance),"gates":gates,"spawns":spawns,"props":[],"paletteId":region.paletteId}
	var required: Array[String]=[]
	for row in members:
		if row.archetype not in required:
			required.append(row.archetype)
	required.sort()
	return {"ok":true,"layout":projected_layout,"members":members,"creatures":creatures,"arrival":arrival,"fromZone":from_zone,"gateMapping":mapping,"sitePlacements":site_placements,"waypoint":m.waypoint.duplicate(true),"origin":m.origin.duplicate(true),"tileSize":m.tileSize,"sectors":m.sectors.duplicate(true),"routes":m.routes.duplicate(true),"profiles":{},"requiredProfiles":required,"expandedRosterMembers":roster_expanded,"squareReservationConflicts":audit.get("squareReservationConflicts",-1),"populationProvider":"v2_exact_members","requiresNewExpedition":true,"requiresV2Consumers":true,"runtimeEnabled":false}

## Attach profiles calculated and verified by A's battle authority, never synthesize
## stats. Rebuild projection so an altered candidate cannot be bound.
static func bind_profiles(m: Dictionary,from_zone: String,snapshot: Dictionary)->Dictionary:
	var p:=project(m,from_zone)
	if not p.ok:
		return p
	if snapshot.get("zoneId")!=m.zoneId or snapshot.get("seed")!=m.seed or snapshot.get("level")!=m.level or snapshot.get("difficultyIndex")!=m.difficultyIndex or typeof(snapshot.get("byArchetype"))!=TYPE_DICTIONARY:
		return _error("profile_context")
	for key in p.requiredProfiles:
		var profile: Variant=snapshot.byArchetype.get(key)
		if typeof(profile)!=TYPE_DICTIONARY or profile.is_empty() or not Rules.integer(profile.get("level"),m.level,m.level):
			return _error("profile_missing")
	for row in p.members:
		p.profiles[row.id]=snapshot.byArchetype[row.archetype].duplicate(true)
	return p
