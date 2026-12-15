extends RefCounted
## Safe V2 hubs use an explicit schema; no legacy town or services are activated.
const World=preload("res://scripts/world_v2/world_catalog.gd")
const Hubs=preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
const Fixture=preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const VERSION:="edran-region-v2-hub-1"
const BIOMES:=["forest","ash","frost","citadel","abyss"]

static func project(raw:Dictionary,from_zone:String="")->Dictionary:
	var id:Variant=raw.get("zoneId")
	var seed:Variant=raw.get("seed")
	if not id is String or not seed is int or seed<0 or seed>4294967295:return {}
	var hub:=World.get_hub(id)
	if hub.is_empty():return {}
	var canonical:=Hubs.generate_hub(id,seed)
	if canonical.is_empty() or canonical!=raw or not Fixture.audit(canonical).get("valid",false):return {}
	var arrival:Dictionary=raw.entrance.duplicate(true) if from_zone.is_empty() else {}
	var gates:Array[Dictionary]=[]
	for g in raw.gates:
		var back:=World.gate(g.toZone,id)
		if back.is_empty() or back.id!=g.returnGateId or back.returnGateId!=g.gateId:return {}
		gates.append(g.duplicate(true))
		if g.toZone==from_zone and not World.get_region(from_zone).is_empty():
			arrival={"x":g.x,"y":g.y}
	# Never use a legacy town/interior to enter this new hub.
	if arrival.is_empty():return {}
	var layout:Dictionary={"version":VERSION,"zoneId":id,"seed":seed,"level":raw.level,"difficultyIndex":0,"width":raw.width,"height":raw.height,"tiles":raw.tiles.duplicate(true),"entrance":raw.entrance.duplicate(true),"gates":gates,"spawns":[],"props":[],"paletteId":BIOMES[hub.actIndex]}
	return {"ok":true,"layout":layout,"members":[],"creatures":{},"requiredProfiles":[],"profiles":{},"arrival":arrival,"fromZone":from_zone,"sitePlacements":[],"waypoint":raw.waypoint.duplicate(true),"origin":raw.origin.duplicate(true),"tileSize":raw.tileSize,"sectors":raw.sectors.duplicate(true),"routes":raw.routes.duplicate(true),"safeHub":true,"serviceReferences":hub.services.duplicate(),"populationProvider":"v2_exact_members","runtimeEnabled":false}
