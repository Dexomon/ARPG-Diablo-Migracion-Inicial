extends RefCounted
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Legacy = preload("res://scripts/world_core/world_catalog.gd")
const Region = preload("res://scripts/region_core/region_catalog.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Pacing = preload("res://scripts/world_v2/route_pacing/route_pacing.gd")
const Manifest = preload("res://scripts/world_v2/integration_manifest/manifest.gd")
const Packs = preload("res://scripts/world_v2/faction_packs/faction_packs.gd")
const Creature = preload("res://scripts/encounter_core/creature_catalog.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const TARGET_A := "74e02b7220154195b3a0aef1ddf30b36b8fd63b9"

static func graph_row(id: String)->Dictionary:
	var region:=Region.get_region(id)
	if region.is_empty() or region.actIndex==0:
		return {}
	var added: Array[String]=[]
	var removed: Array[String]=[]
	var retained: Array[String]=[]
	var reciprocal:=true
	for to in World.neighbors(id):
		var g:=World.gate(id,to)
		var back:=World.gate(to,id)
		if g.is_empty() or back.is_empty() or g.returnGateId!=back.id or back.returnGateId!=g.id:
			reciprocal=false
		if Legacy.get_gate(id,to).is_empty():
			added.append(to)
		else:
			retained.append(to)
	for to in Legacy.list_neighbors(id):
		if World.gate(id,to).is_empty():
			removed.append(to)
	return {"zoneId":id,"act":region.actIndex,"added":added,"removed":removed,"retained":retained,"reciprocal":reciprocal,"hubRoute":World.route(id,"hub/act-"+str(region.actIndex),0,region.actIndex),"requiresGraphAdapter":not added.is_empty() or not removed.is_empty()}

## Uses candidate generation, not the active bridge. Never a travel authorization.
static func inspect(id: String, seed: int, difficulty: int)->Dictionary:
	var graph:=graph_row(id)
	if graph.is_empty():
		return {}
	var region:=Region.get_region(id)
	var level: int=region.minLevel
	var m:=Fixture.layout(id,seed,level,difficulty)
	if m.is_empty():
		return {"zoneId":id,"valid":false,"reason":"generation_failed","runtimeCertified":false}
	var errors: Array[String]=[]
	var audit:=Fixture.audit(m)
	if not audit.get("valid",false):
		errors.append("layout_audit")
	if not graph.reciprocal or graph.hubRoute.is_empty():
		errors.append("graph")
	var destinations: Array[String]=[]
	for g in m.gates:
		destinations.append(g.toZone)
	destinations.sort()
	if destinations!=World.neighbors(id):
		errors.append("gate_destinations")
	var pool: Dictionary={}
	for archetype in region.enemyArchetypes:
		var ids: Dictionary={}
		for v in Creature.list_for_zone(id,archetype):
			ids[v.id]=true
		pool[archetype]=ids
	var incompatible:=0
	for p in m.packs:
		for member in p.members:
			if not pool.get(member.archetype,{}).has(member.creatureId):
				incompatible+=1
	var guardian:=Ecology.guardian(id)
	var expected: String=guardian.get("creatureId","")
	if m.guardian.get("creatureId","")!=expected:
		errors.append("guardian")
	for s in m.sites:
		if Sites.get_site(s.siteId).get("zoneId","")!=id:
			errors.append("site")
	var pacing:=Pacing.measure(id,seed,level,difficulty)
	var blockers: Array[String]=["explicit_v2_validator","single_population_provider","arrival_and_travel_authority","site_and_waypoint_adapter","engine_import_and_playtest"]
	if graph.requiresGraphAdapter:
		blockers.append("legacy_graph_diff")
	if incompatible>0:
		blockers.append("roster_projection")
	if audit.get("squareReservationConflicts",0)>0:
		blockers.append("square_reservations")
	return {"zoneId":id,"seed":seed,"valid":errors.is_empty(),"errors":errors,"graph":graph,"audit":audit,"guardianId":expected,"siteCount":m.sites.size(),"rosterIncompatibleMembers":incompatible,"factionGroupCount":Packs.describe(id).get("groups",[]).size(),"maxUncoveredRouteCells":pacing.get("maxUncoveredRouteCells",-1),"blockers":blockers,"runtimeCertified":false}

static func checklist()->Dictionary:
	var rows: Array[Dictionary]=[]
	for z in World.list_regions():
		if z.actIndex>0:
			rows.append(graph_row(z.id))
	return {"targetA":TARGET_A,"regions":rows,"manifest":Manifest.review(),"gaps":Manifest.integration_gaps(),"runtimeCertified":false,"activationAllowed":false}
