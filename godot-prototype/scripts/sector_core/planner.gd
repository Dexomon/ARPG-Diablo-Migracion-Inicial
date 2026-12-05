extends RefCounted
## Pure visual-sector intention planner. Never hides actors, floors or collisions.
const Validator:=preload("res://scripts/region_core/region_validator.gd")
const SECTOR_SIZE:=12
const VERSION:="edran-sector-plan-1"
const MAX_SECTORS:=36
const MAX_COST:=16384
const MAX_BUDGET:=589824

static func describe(layout:Dictionary)->Array[Dictionary]:
	if not Validator.validate(layout): return []
	return _describe(layout)
static func _describe(layout:Dictionary)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	for sy in range(ceili(layout.height/12.0)):
		for sx in range(ceili(layout.width/12.0)):
			var x:=sx*SECTOR_SIZE;var y:=sy*SECTOR_SIZE
			var width:=mini(SECTOR_SIZE,layout.width-x);var height:=mini(SECTOR_SIZE,layout.height-y)
			var floors:=0
			for cy in range(y,y+height):
				for cx in range(x,x+width):
					if layout.tiles[cy][cx]==0: floors+=1
			result.append({"id":_id(Vector2i(sx,sy)),"x":x,"y":y,"width":width,"height":height,"floorCells":floors})
	return result
static func plan(layout:Dictionary,player_cell:Dictionary,previous_state:Dictionary,options:Dictionary)->Dictionary:
	if not Validator.validate(layout) or not _point(player_cell,layout,true): return {}
	if options.size()!=7 or not _point(options.get("cameraCell"),layout,false): return {}
	var tile:Variant=options.get("tileSize")
	var expected:=9 if layout.zoneId.begins_with("f") else 6
	if typeof(tile) not in [TYPE_INT,TYPE_FLOAT] or tile!=expected: return {}
	if not _int(options.get("loadRadius"),0,3) or not _int(options.get("unloadRadius"),options.loadRadius+1,5) or not _int(options.get("maxInstances"),0,MAX_BUDGET) or not _int(options.get("maxOperations"),1,MAX_SECTORS): return {}
	if typeof(options.get("instanceCosts"))!=TYPE_DICTIONARY: return {}
	var sectors:=_describe(layout)
	var costs:Dictionary=options.instanceCosts
	if costs.size()!=sectors.size(): return {}
	var coords:Dictionary={}
	for sector in sectors:
		if not _int(costs.get(sector.id),0,MAX_COST): return {}
		coords[sector.id]=_cell_sector(sector.x,sector.y)
	var key:="%s/%s/%d/%d/%d/%dx%d"%[layout.version,layout.zoneId,layout.seed,layout.level,layout.difficultyIndex,layout.width,layout.height]
	var loaded:Dictionary={}
	var total:=0
	if not previous_state.is_empty():
		if previous_state.size()!=3 or typeof(previous_state.get("version"))!=TYPE_STRING or previous_state.version!=VERSION or typeof(previous_state.get("layoutKey"))!=TYPE_STRING or previous_state.layoutKey!=key or typeof(previous_state.get("loaded"))!=TYPE_ARRAY or previous_state.loaded.size()>sectors.size(): return {}
		var last:=""
		for id in previous_state.loaded:
			if typeof(id)!=TYPE_STRING or id.length()>16 or not coords.has(id) or id<=last: return {}
			loaded[id]=true;total+=costs[id];last=id
		if total>options.maxInstances: return {}
	var player:=_cell_sector(player_cell.x,player_cell.y)
	var camera:=_cell_sector(options.cameraCell.x,options.cameraCell.y)
	var player_id:=_id(player)
	var essential_map:Dictionary={player_id:true}
	for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
		var id:=_id(player+d)
		if coords.has(id): essential_map[id]=true
	for gate in layout.gates: essential_map[_id(_cell_sector(gate.x,gate.y))]=true
	var essential:Array[String]=[]
	essential.assign(essential_map.keys())
	essential.sort_custom(func(a:String,b:String)->bool:
		if a==player_id: return b!=player_id
		if b==player_id: return false
		var da:=_dist(coords[a],player);var db:=_dist(coords[b],player)
		return da<db or (da==db and a<b))
	var essential_cost:=0
	for id in essential: essential_cost+=costs[id]
	var target:Array[String]=essential.duplicate()
	var ops:Array[Dictionary]=[]
	if essential_cost>options.maxInstances:
		return _report(key,loaded,ops,total,essential,target,player_id,_id(camera),expected,"essential_over_budget")
	var weights:Dictionary={}
	var optional:Array[String]=[]
	for id in coords:
		if essential_map.has(id): continue
		var d:=mini(_dist(coords[id],player),_dist(coords[id],camera))
		var already:=loaded.has(id)
		if d<=(options.unloadRadius if already else options.loadRadius):
			# Keep prior sectors one distance unit longer when competing for budget.
			weights[id]=d*2-int(already)*2
			optional.append(id)
	optional.sort_custom(func(a:String,b:String)->bool:
		if weights[a]!=weights[b]: return weights[a]<weights[b]
		if loaded.has(a)!=loaded.has(b): return loaded.has(a)
		return a<b)
	var desired_cost:=essential_cost
	for id in optional:
		if desired_cost+costs[id]<=options.maxInstances:
			desired_cost+=costs[id];target.append(id)
	var target_map:Dictionary={}
	for id in target: target_map[id]=true
	var evict:Array[String]=[]
	for id in loaded:
		if not target_map.has(id): evict.append(id)
	evict.sort_custom(func(a:String,b:String)->bool:
		var da:=mini(_dist(coords[a],player),_dist(coords[a],camera))
		var db:=mini(_dist(coords[b],player),_dist(coords[b],camera))
		return da>db or (da==db and a<b))
	var eviction_cursor:=0
	for unused in range(options.maxOperations):
		var missing:=""
		for id in target:
			if not loaded.has(id):
				missing=id;break
		if not missing.is_empty() and total+costs[missing]<=options.maxInstances:
			loaded[missing]=true;total+=costs[missing]
			ops.append({"kind":"load","sectorId":missing,"instanceCost":costs[missing]})
		elif eviction_cursor<evict.size():
			var id:=evict[eviction_cursor];eviction_cursor+=1
			loaded.erase(id);total-=costs[id]
			ops.append({"kind":"unload","sectorId":id,"instanceCost":costs[id]})
		else:
			break
	var status:="settled" if loaded.size()==target.size() else "transition"
	for id in target:
		if not loaded.has(id): status="transition";break
	for id in essential:
		if not loaded.has(id): status="warming";break
	return _report(key,loaded,ops,total,essential,target,player_id,_id(camera),expected,status)
static func _report(key:String,loaded:Dictionary,ops:Array[Dictionary],total:int,essential:Array[String],target:Array[String],player_id:String,camera_id:String,tile:int,status:String)->Dictionary:
	var list:Array[String]=[]
	list.assign(loaded.keys());list.sort()
	var pending:Array[String]=[]
	for id in essential:
		if not loaded.has(id): pending.append(id)
	return {"version":VERSION,"state":{"version":VERSION,"layoutKey":key,"loaded":list},"operations":ops,"instanceCount":total,"essential":essential,"pendingEssential":pending,"target":target,"playerSector":player_id,"cameraSector":camera_id,"tileSize":tile,"sectorSize":SECTOR_SIZE,"status":status}
static func _id(p:Vector2i)->String:
	return "sector/%d/%d"%[p.x,p.y]
static func _cell_sector(x:int,y:int)->Vector2i:
	return Vector2i(x/SECTOR_SIZE,y/SECTOR_SIZE)
static func _dist(a:Vector2i,b:Vector2i)->int:
	return maxi(absi(a.x-b.x),absi(a.y-b.y))
static func _int(v:Variant,lo:int,hi:int)->bool:
	return typeof(v)==TYPE_INT and v>=lo and v<=hi
static func _point(v:Variant,layout:Dictionary,floor_only:bool)->bool:
	if typeof(v)!=TYPE_DICTIONARY or v.size()!=2 or not _int(v.get("x"),0,layout.width-1) or not _int(v.get("y"),0,layout.height-1): return false
	return not floor_only or layout.tiles[v.y][v.x]==0
