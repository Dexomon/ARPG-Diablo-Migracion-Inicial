extends RefCounted
const Adapter = preload("res://scripts/world_v2/endgame_region_adapter/adapter.gd")
const Layouts = preload("res://scripts/world_v2/dungeon_layout_variants/layout_variants.gd")
const Path = preload("res://scripts/world_v2/dungeon_variants/dungeon_variants.gd")

static func _cell(row: Dictionary) -> Vector2i:
	return Vector2i(row.x,row.y)

# Compare the direct itinerary with an optional survey of a free side tile.
# A longer walk never changes an activity's deadline.
static func compare(id: String, quote: Dictionary, access: Array, field: Dictionary, metrics: Array) -> Dictionary:
	var projection := Adapter.project(id,quote,access,field,metrics)
	if projection.is_empty(): return {}
	var plan := Adapter.Plans.get_plan(id)
	var spec := "dungeon-variant/%d/%s"%[plan.act,plan.dungeonId]
	var ctx: Dictionary=quote.context
	var variant := Layouts.generate(spec,ctx.seed,ctx.level,field.difficultyIndex)
	if variant.is_empty() or variant.returnZone not in access: return {}
	var exit := Adapter.Travel.route(variant.returnZone,projection.hub,ctx.seed,ctx.level,access)
	if exit.is_empty(): return {}
	var m: Dictionary=variant.layout
	var used := {}
	for p in variant.mainPath+m.spawns: used[_cell(p)]=true
	var start := _cell(m.entrance)
	var end := _cell(m.exit)
	var candidates := []
	for i in range(1,m.rooms.size()-1):
		var room: Dictionary=m.rooms[i]
		for y in range(room.y+1,room.y+room.height-1):
			for x in range(room.x+1,room.x+room.width-1):
				var p := Vector2i(x,y)
				if not used.has(p): candidates.append(p)
	for i in candidates.size():
		var p: Vector2i=candidates[(i+ctx.seed)%candidates.size()]
		var a := Path._path(m,start,p)
		var b := Path._path(m,p,end)
		if a.is_empty() or b.is_empty() or a.size()+b.size()-1<=variant.mainPath.size(): continue
		var detour: Array=a+b.slice(1)
		return {"planId":id,"variantId":spec,"inspection":{"x":p.x,"y":p.y},
			"direct":variant.mainPath,"optional":detour,"additionalSteps":detour.size()-variant.mainPath.size(),
			"members":m.spawns.size(),"per1000Floor":1000.0*m.spawns.size()/variant.floorCount,
			"exitRoute":exit.nodes,"timeLimitMs":quote.timeLimitMs,"runtimeEnabled":false}
	return {}
