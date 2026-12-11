extends RefCounted
## Additive surface annotations, never alters geometry or actor placement.
const Data = preload("terrain_data.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const VERSION := "edran-terrain-variation-1"

static func _rank(seed: int,key: String)->int:
	var h := 2166136261
	for b in ("%d|%s"%[seed,key]).to_utf8_buffer():
		h=((h^b)*16777619)&4294967295
	return h

static func project(layout: Dictionary, variant_seed: int)->Dictionary:
	if variant_seed<0 or variant_seed>4294967295 or not Data.DATA.has(layout.get("zoneId","")):
		return {}
	for key in ["seed","level","difficultyIndex"]:
		if typeof(layout.get(key))!=TYPE_INT:
			return {}
	var canonical := Fixture.layout(layout.zoneId,layout.seed,layout.level,layout.difficultyIndex)
	if canonical.is_empty() or canonical!=layout:
		return {}
	var palette: Array=Data.DATA[layout.zoneId]
	var sectors: Array[Dictionary]=[]
	var routes: Array[Dictionary]=[]
	var used := {}
	var reserved := {}
	for p in [layout.entrance,layout.waypoint]+layout.gates+layout.sites:
		var radius: int=3 if p==layout.entrance or p in layout.gates else (2 if p==layout.waypoint else 1)
		for y in range(-radius,radius+1):
			for x in range(-radius,radius+1):
				reserved[Vector2i(p.x+x,p.y+y)]=true
	if not layout.guardian.is_empty():
		for y in range(-3,4):
			for x in range(-3,4):
				reserved[Vector2i(layout.guardian.x+x,layout.guardian.y+y)]=true
	for route in layout.routes:
		var surface: String=palette[_rank(variant_seed,route.id)%palette.size()]
		routes.append({"routeId":route.id,"surface":surface,"decorativeOnly":true,"footprintCells":0})
		used[surface]=true
		for p in route.points:
			for y in range(-1,2):
				for x in range(-1,2):
					reserved[Vector2i(p.x+x,p.y+y)]=true
	for sector in layout.sectors:
		var surface: String=palette[_rank(variant_seed,sector.id)%palette.size()]
		sectors.append({"sectorId":sector.id,"surface":surface,"decorativeOnly":true,"footprintCells":0})
		used[surface]=true
	var reserved_floor:=0
	for p in reserved:
		if p.x>0 and p.y>0 and p.x<layout.width-1 and p.y<layout.height-1 and layout.tiles[p.y][p.x]==0:
			reserved_floor+=1
	return {"version":VERSION,"zoneId":layout.zoneId,"layoutSeed":layout.seed,"variantSeed":variant_seed,"sectorSurfaces":sectors,"routeSurfaces":routes,"metrics":{"distinctSurfaces":used.size(),"sectorCount":sectors.size(),"routeCount":routes.size(),"cycleRank":routes.size()-sectors.size()+1,"reservedFloorCells":reserved_floor,"newFootprintCells":0},"physicalChanges":false}

static func validate(layout: Dictionary, variation: Dictionary)->bool:
	if typeof(variation.get("variantSeed"))!=TYPE_INT:
		return false
	var expected := project(layout,variation.variantSeed)
	return not expected.is_empty() and expected==variation
