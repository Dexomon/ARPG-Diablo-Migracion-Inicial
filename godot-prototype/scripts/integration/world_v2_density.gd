extends RefCounted
## Additive roster expansion for the actual V2 fixture. Never regenerate or
## relocate an existing member; older checkpoints retain their exact IDs.
const MAX_MEMBERS := 4095 # reserve one slot for a guardian
const MAX_PACK := 15
const PATROL_FRACTION := .20
const STEPS := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

static func _cell(row: Dictionary) -> Vector2i:
	return Vector2i(row.x,row.y)

static func _reserve(blocked: Dictionary, p: Vector2i, radius: int) -> void:
	for y in range(-radius,radius+1):
		for x in range(-radius,radius+1):
			blocked[p+Vector2i(x,y)] = true

static func _legal(m: Dictionary, p: Vector2i, blocked: Dictionary, used: Dictionary) -> bool:
	return p.x>0 and p.y>0 and p.x<m.width-1 and p.y<m.height-1 and m.tiles[p.y][p.x]==0 and not blocked.has(p) and not used.has(p)

static func _distance(a: Vector2i,b: Vector2i) -> int:
	return absi(a.x-b.x)+absi(a.y-b.y)

# Expand only through cardinally connected legal cells inside the group's
# original 5x5 footprint. Both paths and square reservation margins stay free.
static func _grow_cells(m: Dictionary, anchor: Vector2i, occupied: Dictionary, blocked: Dictionary, used: Dictionary, count: int) -> Array[Vector2i]:
	var added: Array[Vector2i] = []
	if count<=0: return added
	var connected := {anchor:true}
	var queue: Array[Vector2i] = [anchor]
	var cursor := 0
	while cursor<queue.size() and added.size()<count:
		var p: Vector2i = queue[cursor]
		cursor+=1
		for step in STEPS:
			var q: Vector2i = p+step
			if maxi(absi(q.x-anchor.x),absi(q.y-anchor.y))>2 or connected.has(q):
				continue
			if occupied.has(q):
				connected[q]=true
				queue.append(q)
			elif _legal(m,q,blocked,used):
				connected[q]=true
				queue.append(q)
				added.append(q)
				if added.size()==count: break
	return added

static func _copy_member(template: Dictionary, key: String, index: int, p: Vector2i) -> Dictionary:
	var row := template.duplicate(true)
	row.id = key+"/"+str(index)
	row.x = p.x
	row.y = p.y
	return row

static func _regular(members: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for row in members:
		if row.archetype not in ["élite","jefe"]: result.append(row)
	return result

static func expand(m: Dictionary) -> Dictionary:
	if m.is_empty() or m.packs.is_empty(): return m
	var old_count: int = m.metrics.memberCount
	var old_packs: int = m.packs.size()
	var used := {}
	var blocked := {}
	var anchors: Array[Vector2i] = []
	var families := {}
	for row in [m.entrance]+m.gates+([m.guardian] if not m.guardian.is_empty() else []):
		_reserve(blocked,_cell(row),3)
	_reserve(blocked,_cell(m.waypoint),2)
	for row in m.sites: _reserve(blocked,_cell(row),1)
	for route in m.routes:
		for row in route.points: _reserve(blocked,_cell(row),1)
	for pack in m.packs:
		anchors.append(_cell(pack.members[0]))
		for row in pack.members:
			used[_cell(row)]=true
			families[row.familyKey]=true
	# Append to existing groups first. All previous rows stay byte-for-byte
	# equal, with the same sequence/id/archetype/creature.
	var count := old_count
	for i in old_packs:
		var pack: Dictionary = m.packs[i]
		var templates := _regular(pack.members)
		if templates.is_empty(): continue
		var occupied := {}
		for row in pack.members: occupied[_cell(row)]=true
		var target := mini(MAX_PACK,maxi(12,pack.members.size()+3))
		var extra := _grow_cells(m,anchors[i],occupied,blocked,used,mini(target-pack.members.size(),MAX_MEMBERS-count))
		for p in extra:
			var slot: int = pack.members.size()
			var template: Dictionary = templates[posmod(int(m.seed)+i+slot,templates.size())]
			pack.members.append(_copy_member(template,pack.id,slot,p))
			used[p]=true
			count+=1
	# New packs preferentially fill empty sectors. Coarse candidate grid
	# avoids an expensive per-tile ranking, and new centres are kept apart.
	var candidates: Array[Dictionary] = []
	for sector in m.sectors:
		var rect := Rect2i(Vector2i(sector.x-floori(float(sector.w)/2.0),sector.y-floori(float(sector.h)/2.0)),Vector2i(sector.w,sector.h))
		for y in range(rect.position.y+1,rect.end.y-1,3):
			for x in range(rect.position.x+1,rect.end.x-1,3):
				var p := Vector2i(x,y)
				if not _legal(m,p,blocked,used): continue
				var nearest := 10000
				for anchor in anchors: nearest=mini(nearest,_distance(anchor,p))
				candidates.append({"point":p,"sector":sector.id,"distance":nearest})
	candidates.sort_custom(func(a,b):
		if a.distance!=b.distance: return a.distance>b.distance
		if a.point.y!=b.point.y: return a.point.y<b.point.y
		return a.point.x<b.point.x)
	var new_anchors: Array[Vector2i] = []
	var previous_target := maxi(1,ceili(float(old_packs)*.25))
	var desired := previous_target + ceili(float(old_packs)*PATROL_FRACTION)
	for candidate in candidates:
		if new_anchors.size()>=desired or MAX_MEMBERS-count<6: break
		var p: Vector2i = candidate.point
		if not _legal(m,p,blocked,used): continue
		var clear := true
		for anchor in new_anchors:
			if _distance(anchor,p)<4: clear=false; break
		if not clear: continue
		var goal := mini(14,10+posmod(int(m.seed)+p.x*7+p.y*3,5))
		# Smaller independent patrols in the gaps, never a new elite.
		if new_anchors.size() >= previous_target:
			if candidate.distance < 4: break
			goal = 6+posmod(int(m.seed)+p.x+p.y*3,4)
		var cells: Array[Vector2i] = [p]
		cells.append_array(_grow_cells(m,p,{p:true},blocked,used,mini(goal-1,MAX_MEMBERS-count-1)))
		if cells.size()<6: continue
		var index: int = m.packs.size()
		var template_pack: Dictionary = m.packs[posmod(int(m.seed)+index,old_packs)]
		var templates := _regular(template_pack.members)
		if templates.is_empty(): continue
		var key := "pack-v2/%s/%d" % [m.zoneId,index]
		var members: Array[Dictionary] = []
		for i in cells.size():
			var template: Dictionary = templates[posmod(index+i,templates.size())]
			members.append(_copy_member(template,key,i,cells[i]))
			used[cells[i]]=true
		m.packs.append({"id":key,"sectorId":candidate.sector,"members":members})
		new_anchors.append(p)
		count+=members.size()
	m.metrics.memberCount=count
	m.metrics.target=maxi(int(m.metrics.target),count)
	m.metrics.familyCount=families.size()
	m.metrics.densityPer1000=floori(float(count*1000)/float(m.metrics.floorCount))
	return m
