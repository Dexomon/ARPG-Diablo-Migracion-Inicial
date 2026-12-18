extends RefCounted
const Wandering = preload("res://scripts/world_v2/wandering_encounter_fixtures/wandering.gd")
const Paths = Wandering.Paths
const STALLS := ["Archivo del rocío","Telar de las luciérnagas","Casa de los ecos"]
const OBJECTIVES := ["Registrá la marca del transportista","Reconocé la trama perdida","Devolvé el sello a la feria"]

# The incoming secret path is projected again so that return always refers
# to the actual discovered site. No gateway is added to the regional layout.
static func entrance(region: Dictionary, access: Array, discoveries: Array, protected: Array=[]) -> Dictionary:
	var secret := Paths.project(region,access,discoveries,protected)
	if secret.is_empty(): return {}
	return {"zone":region.zoneId,"site":secret.siteId,"back":secret.returnRoute,"travelAllowed":false}

static func plan(zone: String, seed: int, budget: int) -> Dictionary:
	if Paths.World.get_region(zone).is_empty() or not Paths.Rules.integer(seed,0,Paths.Rules.MAX_SEED): return {}
	if not Paths.Rules.integer(budget,3,14): return {}
	var rng := Paths.Rules.LocalRng.new(seed)
	var tiles := []
	var map := {"width":29,"height":21,"tiles":tiles,"waypoint":{"x":2,"y":10}}
	for y in map.height:
		var row := []
		for x in map.width:
			var wall: bool= x==0 or x==28 or y==0 or y==20
			var booth: bool= x%6==0 and y!=10 and y%5!=0 and rng.between(0,3)>0
			row.append(1 if wall or booth else 0)
		tiles.append(row)
	var merchants := []
	var stops := []
	var blocked := {}
	for i in budget:
		var p := Vector2i(4+3*(i%7),rng.between(2,8) if i<7 else rng.between(12,18))
		blocked[p]=true
		merchants.append({"id":"fair/"+str(i),"x":p.x,"y":p.y})
	for i in STALLS.size():
		var target: Dictionary=merchants[i*int(budget/3.0)]
		var trip := Wandering._trip(map,Paths._cell(map,target),blocked)
		if trip.is_empty(): return {}
		stops.append({"name":STALLS[i],"task":OBJECTIVES[i],"contact":target.id,"trip":trip})
	return {"name":"Feria de las tres lunas","map":map,"entry":map.waypoint.duplicate(),"returnZone":zone,
		"merchants":merchants,"objectives":stops,"runtimeEnabled":false,"travelAllowed":false}
