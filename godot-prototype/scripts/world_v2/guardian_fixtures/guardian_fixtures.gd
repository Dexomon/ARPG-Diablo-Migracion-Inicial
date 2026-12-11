extends RefCounted
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const Packs = preload("res://scripts/world_v2/faction_packs/faction_packs.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
const DIRS := [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const THRESHOLDS := [70,40,15]

static func _cell(m: Dictionary, v: Variant) -> Vector2i:
	if typeof(v)!=TYPE_DICTIONARY or not Rules.integer(v.get("x"),1,m.width-2) or not Rules.integer(v.get("y"),1,m.height-2):
		return Vector2i(-1,-1)
	return Vector2i(v.x,v.y)

static func _floor(m: Dictionary,p: Vector2i) -> bool:
	return p.x>0 and p.y>0 and p.x<m.width-1 and p.y<m.height-1 and m.tiles[p.y][p.x]==0

static func _reserve(blocked: Dictionary,p: Vector2i,radius: int) -> void:
	for y in range(-radius,radius+1):
		for x in range(-radius,radius+1):
			blocked[p+Vector2i(x,y)]=true

static func _valid_grid(m: Dictionary) -> bool:
	if m.get("version")!="edran-world-v2-layout-1" or not Rules.integer(m.get("width"),3,512) or not Rules.integer(m.get("height"),3,512) or not Rules.integer(m.get("seed"),0,Rules.MAX_SEED):
		return false
	if typeof(m.get("zoneId"))!=TYPE_STRING or typeof(m.get("tiles"))!=TYPE_ARRAY or m.tiles.size()!=m.height:
		return false
	for row in m.tiles:
		if typeof(row)!=TYPE_ARRAY or row.size()!=m.width:
			return false
		for tile in row:
			if not Rules.integer(tile,0,1):
				return false
	for k in ["gates","sites","routes","packs"]:
		if typeof(m.get(k))!=TYPE_ARRAY or m[k].size()>4096:
			return false
	return typeof(m.get("guardian"))==TYPE_DICTIONARY

static func _reachable(m: Dictionary, start: Vector2i, blocked: Dictionary = {}) -> Dictionary:
	var seen := {}
	if not _floor(m,start) or blocked.has(start):
		return seen
	var queue: Array[Vector2i]=[start]
	seen[start]=true
	var i:=0
	while i<queue.size():
		var p:=queue[i]
		i+=1
		for d in DIRS:
			var q:Vector2i=p+d
			if _floor(m,q) and not blocked.has(q) and not seen.has(q):
				seen[q]=true
				queue.append(q)
	return seen

## Describes crossed thresholds only. A owns HP, time, phase and effects.
static func phase_fixture(previous_percent: int,current_percent: int,confirmed_phases: Array) -> Dictionary:
	if previous_percent<0 or previous_percent>100 or current_percent<0 or current_percent>previous_percent or confirmed_phases.size()>3:
		return {}
	var seen: Dictionary={}
	for threshold in confirmed_phases:
		if threshold not in THRESHOLDS or seen.has(threshold):
			return {}
		seen[threshold]=true
	var crossed: Array[int]=[]
	if current_percent>0:
		for threshold in THRESHOLDS:
			if previous_percent>=threshold and current_percent<threshold and not seen.has(threshold):
				crossed.append(threshold)
	return {"crossed":crossed,"defeated":current_percent==0,"runtimeEnabled":false}

## One candidate placement only; the authority supplies actual owner identity,
## eligibility and whether reinforcements have already occurred.
static func project(m: Dictionary, owner_id: String, confirmed_creature_id: String, defeated: bool, reinforced_already: bool, extra_reserved: Array) -> Dictionary:
	if defeated or reinforced_already or not Rules.ascii_id(owner_id,80) or not _valid_grid(m):
		return {}
	if extra_reserved.size()>m.width*m.height:
		return {}
	var boss:=Ecology.guardian(m.zoneId)
	if boss.is_empty() or boss.creatureId!=confirmed_creature_id or m.guardian.get("creatureId")!=confirmed_creature_id:
		return {}
	var anchor:=_cell(m,m.guardian)
	var entrance:=_cell(m,m.get("entrance"))
	var reachable:=_reachable(m,entrance)
	if not reachable.has(anchor) or m.gates.is_empty():
		return {}
	var blocked:Dictionary={}
	_reserve(blocked,anchor,1)
	_reserve(blocked,entrance,2)
	for g in m.gates:
		var p:=_cell(m,g)
		if not reachable.has(p):
			return {}
		_reserve(blocked,p,2)
	var stone:=_cell(m,m.get("waypoint"))
	if not reachable.has(stone):
		return {}
	_reserve(blocked,stone,2)
	for s in m.sites:
		var p:=_cell(m,s)
		if not reachable.has(p):
			return {}
		_reserve(blocked,p,1)
	for route in m.routes:
		if typeof(route)!=TYPE_DICTIONARY or typeof(route.get("points"))!=TYPE_ARRAY:
			return {}
		for cell in route.points:
			var p:=_cell(m,cell)
			if not reachable.has(p):
				return {}
			blocked[p]=true
	for pack in m.packs:
		if typeof(pack)!=TYPE_DICTIONARY or typeof(pack.get("members"))!=TYPE_ARRAY:
			return {}
		for member in pack.members:
			var p:=_cell(m,member)
			if not reachable.has(p):
				return {}
			blocked[p]=true
	for cell in extra_reserved:
		var p:=_cell(m,cell)
		if not reachable.has(p):
			return {}
		blocked[p]=true
	var pools:=Packs.describe(m.zoneId)
	if pools.is_empty() or pools.groups.is_empty():
		return {}
	var group: Dictionary=pools.groups[m.seed%pools.groups.size()]
	var legal: Array[Dictionary]=[]
	for row in group.profiles.normal:
		if row.role!="support":
			legal.append(row)
	if legal.is_empty():
		return {}
	var cells: Array[Vector2i]=[]
	for radius in range(2,7):
		for dy in range(-radius,radius+1):
			for dx in range(-radius,radius+1):
				if maxi(absi(dx),absi(dy))!=radius:
					continue
				var p:=anchor+Vector2i(dx,dy)
				if reachable.has(p) and not blocked.has(p):
					cells.append(p)
	var chosen: Array[Dictionary]=[]
	var occupancy: Dictionary={}
	for p in cells:
		if chosen.size()>=4:
			break
		# Ensure the four candidate points do not collectively cut an exit.
		occupancy[p]=true
		var remaining:=_reachable(m,entrance,occupancy)
		var exits_ok:=remaining.has(anchor)
		for gate in m.gates:
			if not remaining.has(_cell(m,gate)):
				exits_ok=false
		if not exits_ok:
			occupancy.erase(p)
			continue
		var row:Dictionary=legal[(m.seed+chosen.size())%legal.size()]
		chosen.append({"slotIndex":chosen.size(),"x":p.x,"y":p.y,"creatureId":row.creatureId,"archetype":"normal","role":row.role})
	if chosen.size()!=4:
		return {}
	return {"version":"edran-guardian-placement-fixture-1","zoneId":m.zoneId,"ownerId":owner_id,"guardianId":boss.creatureId,
		"members":chosen,"reinforcementCount":4,"requiresAuthority":true,"runtimeEnabled":false}
