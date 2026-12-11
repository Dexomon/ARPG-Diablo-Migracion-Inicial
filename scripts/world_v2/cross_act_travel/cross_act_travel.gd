extends RefCounted
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Legacy = preload("res://scripts/world_core/world_catalog.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Hubs = preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
const Adapter = preload("res://scripts/world_v2/runtime_adapter/runtime_adapter.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")

static func _meta(id: String)->Dictionary:
	var region:=Regions.get_region(id)
	if not region.is_empty():
		return {"actIndex":region.actIndex,"minLevel":region.minLevel,"maxLevel":region.maxLevel,"legacy":false,"hub":false}
	var hub:=World.get_hub(id)
	if not hub.is_empty():
		var entry:=Regions.get_region(hub.entryZone)
		return {"actIndex":hub.actIndex,"minLevel":entry.minLevel,"maxLevel":entry.maxLevel,"legacy":false,"hub":true}
	var old:=Legacy.get_zone(id)
	if not old.is_empty() and old.safe:
		return {"actIndex":-1,"minLevel":1,"maxLevel":70,"legacy":true,"hub":id=="town"}
	return {}

static func _valid_access(accessible: Array)->bool:
	if accessible.size()>45:
		return false
	var seen: Dictionary={}
	for id in accessible:
		if typeof(id)!=TYPE_STRING or _meta(id).is_empty() or seen.has(id):
			return false
		seen[id]=true
	return true

static func _allowed(id: String,level: int,access: Array,legacy: bool)->bool:
	var meta:=_meta(id)
	return not meta.is_empty() and id in access and level>=meta.minLevel and (not meta.legacy or legacy)

## Confirmed accessible IDs are inputs from A, not an unlock list produced here.
## By default no path through legacy town/interiors; opt-in lists external boundaries only.
static func route(from_id: String,to_id: String,seed: int,level: int,accessible: Array,include_legacy: bool=false)->Dictionary:
	if not Rules.integer(seed,0,Rules.MAX_SEED) or not Rules.integer(level,1,70) or not _valid_access(accessible) or not _allowed(from_id,level,accessible,include_legacy) or not _allowed(to_id,level,accessible,include_legacy):
		return {}
	var q: Array[String]=[from_id]
	var prev: Dictionary={from_id:""}
	var cursor:=0
	while cursor<q.size():
		var id:=q[cursor]
		cursor+=1
		if id==to_id:
			var nodes: Array[String]=[]
			while not id.is_empty():
				nodes.push_front(id)
				id=prev[id]
			var legs: Array[Dictionary]=[]
			for i in range(1,nodes.size()):
				var g:=World.gate(nodes[i-1],nodes[i])
				g["legacyBoundary"]=_meta(nodes[i-1]).legacy or _meta(nodes[i]).legacy
				legs.append(g)
			return {"nodes":nodes,"legs":legs,"requiresAuthority":true,"requiresNewExpedition":true,"travelAllowed":false}
		var neighbors:=World.neighbors(id)
		for i in range(neighbors.size()):
			var next: String=neighbors[(i+seed%neighbors.size())%neighbors.size()]
			if not prev.has(next) and _allowed(next,level,accessible,include_legacy):
				prev[next]=id
				q.append(next)
	return {}

## Explicit frozen per-zone levels/difficulties are supplied by A. No clamping,
## no regeneration from a mutable player level; hub has fixed candidate context.
static func _layout(id: String,seed: int,contexts: Dictionary)->Dictionary:
	var meta:=_meta(id)
	if meta.is_empty() or meta.legacy:
		return {}
	if meta.hub:
		return Hubs.generate_hub(id,seed)
	var ctx: Variant=contexts.get(id)
	if typeof(ctx)!=TYPE_DICTIONARY or not Rules.integer(ctx.get("level"),meta.minLevel,meta.maxLevel) or not Rules.integer(ctx.get("difficultyIndex"),0,3):
		return {}
	return Fixture.layout(id,seed,ctx.level,ctx.difficultyIndex)

static func _cell(m: Dictionary,gate_id: String,to_zone: String)->Dictionary:
	for g in m.get("gates",[]):
		if g.gateId==gate_id and g.toZone==to_zone and m.tiles[g.y][g.x]==0:
			return {"x":g.x,"y":g.y}
	return {}

## Only non-legacy links have a complete pair of candidate coordinates.
## Legacy boundaries cannot be used for hybrid travel.
static func edge(from_id: String,to_id: String,gate_id: String,seed: int,level: int,accessible: Array,contexts: Dictionary,include_legacy: bool=false)->Dictionary:
	if not Rules.integer(seed,0,Rules.MAX_SEED) or not Rules.integer(level,1,70) or not _valid_access(accessible) or contexts.size()>35 or not _allowed(from_id,level,accessible,include_legacy) or not _allowed(to_id,level,accessible,include_legacy):
		return {}
	var g:=World.gate(from_id,to_id)
	var back:=World.gate(to_id,from_id)
	if g.is_empty() or back.is_empty() or g.id!=gate_id or g.returnGateId!=back.id or back.returnGateId!=g.id:
		return {}
	var from_meta:=_meta(from_id)
	var to_meta:=_meta(to_id)
	var result: Dictionary={"fromZone":from_id,"toZone":to_id,"gateId":g.id,"returnGateId":back.id,"seed":seed,"requiresAuthority":true,"requiresNewExpedition":true,"travelAllowed":false,"legacyBoundary":from_meta.legacy or to_meta.legacy,"geometryComplete":false}
	var a:=_layout(from_id,seed,contexts)
	var b:=_layout(to_id,seed,contexts)
	if not from_meta.legacy:
		if a.is_empty() or not Fixture.audit(a).get("valid",false):
			return {}
		var cell:=_cell(a,g.id,to_id)
		if cell.is_empty():
			return {}
		result["departure"]=cell
	if not to_meta.legacy:
		if b.is_empty() or not Fixture.audit(b).get("valid",false):
			return {}
		var cell:=_cell(b,back.id,from_id)
		if cell.is_empty():
			return {}
		result["arrival"]=cell
		if not to_meta.hub:
			var p:=Adapter.project(b,from_id)
			if not p.ok or p.arrival!=cell:
				return {}
	result["geometryComplete"]=not result.legacyBoundary
	return result
