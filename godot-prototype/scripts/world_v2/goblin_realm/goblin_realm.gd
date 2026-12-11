extends RefCounted
const Data = preload("realm_data.gd")
const Secret = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const Treasure = preload("res://scripts/world_v2/regional_treasure_sites/treasure_sites.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
static func _reserve(blocked: Dictionary,p: Dictionary,r: int)->void:
	for y in range(-r,r+1):
		for x in range(-r,r+1):
			blocked[Vector2i(p.x+x,p.y+y)]=true
## Candidate only, using confirmed secret discovery. No new realm geometry.
static func project(m: Dictionary, evidence: Dictionary, extra_reserved: Array)->Dictionary:
	if not Rules.ascii_id(evidence.get("characterId"),80) or evidence.get("characterId")!=evidence.get("activeCharacterId") or evidence.get("realmEligible")!=true:
		return {}
	for key in ["accessibleZones","discoveredSiteIds"]:
		if typeof(evidence.get(key))!=TYPE_ARRAY or evidence[key].size()>35:
			return {}
	var row: Dictionary={}
	for spec in Data.DATA:
		if spec.zoneId==m.get("zoneId"):
			row=spec
	if row.is_empty():
		return {}
	for key in ["seed","level","difficultyIndex"]:
		if typeof(m.get(key))!=TYPE_INT:
			return {}
	var canonical:=Fixture.layout(row.zoneId,m.seed,m.level,m.difficultyIndex)
	if canonical.is_empty() or canonical!=m:
		return {}
	var approach:=Secret.project(m,evidence.accessibleZones,evidence.discoveredSiteIds,extra_reserved)
	if approach.is_empty() or approach.siteId!=row.siteId:
		return {}
	var valid_creature:=false
	for v in Ecology.roster(row.zoneId,"normal"):
		if v.creatureId==row.creatureId:
			valid_creature=true
	if not valid_creature:
		return {}
	var blocked: Dictionary={}
	for p in [m.entrance,m.waypoint]+m.gates:
		_reserve(blocked,p,3)
	for p in m.sites:
		_reserve(blocked,p,1)
	for route in m.routes:
		for p in route.points:
			_reserve(blocked,p,1)
	for p in approach.route+extra_reserved:
		_reserve(blocked,p,1)
	for pack in m.packs:
		for p in pack.members:
			_reserve(blocked,p,0)
	var anchor: Dictionary=approach.route.back()
	var cells: Array[Dictionary]=[]
	for radius in range(2,9):
		for y in range(-radius,radius+1):
			for x in range(-radius,radius+1):
				if maxi(absi(x),absi(y))!=radius:
					continue
				var p:=Vector2i(anchor.x+x,anchor.y+y)
				if p.x>0 and p.y>0 and p.x<m.width-1 and p.y<m.height-1 and m.tiles[p.y][p.x]==0 and not blocked.has(p):
					cells.append({"x":p.x,"y":p.y})
	if cells.size()<row.groupSize:
		return {}
	var members: Array[Dictionary]=[]
	for i in range(row.groupSize):
		var p: Dictionary=cells[(m.seed+i)%cells.size()]
		members.append({"slotIndex":i,"x":p.x,"y":p.y,"creatureId":row.creatureId,"archetype":"normal"})
	var references: Dictionary={}
	for ref in Treasure.references():
		if ref.zoneId==row.zoneId:
			references=ref.siteReferences
	return {"id":row.id,"zoneId":row.zoneId,"siteId":row.siteId,"approach":approach.route,"returnApproach":approach.returnRoute,"members":members,"treasureReferences":references.get("buried",[]),"requiresAuthority":true,"runtimeEnabled":false,"travelAllowed":false}
