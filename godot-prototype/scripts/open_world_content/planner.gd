extends RefCounted
const Catalog := preload("catalog.gd")
const Validator := preload("res://scripts/region_core/region_validator.gd")
const VERSION := "edran-sites-1"
const MAX_SITES := 16

static func plan(layout: Dictionary,sites: Array[Dictionary]) -> Array[Dictionary]:
	var report:=plan_report(layout,sites)
	var out: Array[Dictionary]=[]
	out.assign(report.get("placements",[]))
	return out

static func plan_report(layout: Dictionary,sites: Array) -> Dictionary:
	if sites.size()>MAX_SITES or not Validator.validate(layout):
		return {}
	var canonical:=Catalog.list_for_zone(layout.zoneId)
	var selected: Dictionary={}
	for site in sites:
		if typeof(site)!=TYPE_DICTIONARY or typeof(site.get("id"))!=TYPE_STRING or site.id.length()>64 or selected.has(site.id):
			return {}
		var expected:=Catalog.get_site(site.id)
		if expected.is_empty() or expected.zoneId!=layout.zoneId or not exact(site,expected):
			return {}
		selected[site.id]=true
	var blocked: Dictionary={}
	for row in [layout.entrance]+layout.gates+layout.spawns+layout.props:
		_block(blocked,Vector2i(row.x,row.y))
	var buckets: Array=[]
	var used: Array[int]=[]
	for i in range(9):
		buckets.append([])
		used.append(0)
	for y in range(1,layout.height-1):
		for x in range(1,layout.width-1):
			var p:=Vector2i(x,y)
			if layout.tiles[y][x]==0 and not blocked.has(p):
				buckets[sector(x,y,layout.width,layout.height)].append(p)
	var rng:=RandomNumberGenerator.new()
	rng.seed=(layout.seed ^ 0x71c0a123) & 0xffffffff
	var start:=rng.randi_range(0,8)
	var placements: Array[Dictionary]=[]
	var omitted: Array[String]=[]
	for row in canonical:
		if not selected.has(row.id):
			continue
		var best:=-1
		for offset in range(9):
			var s:=(start+offset)%9
			while not buckets[s].is_empty() and blocked.has(buckets[s][-1]):
				buckets[s].pop_back()
			if not buckets[s].is_empty() and (best<0 or used[s]<used[best]):
				best=s
		if best<0:
			omitted.append(row.id)
			continue
		var p: Vector2i
		while not buckets[best].is_empty():
			var index:=rng.randi_range(0,buckets[best].size()-1)
			p=buckets[best][index]
			buckets[best][index]=buckets[best][-1]
			buckets[best].pop_back()
			if not blocked.has(p):
				break
		# At least the last element was free when selecting the bucket.
		placements.append({"siteId":row.id,"x":p.x,"y":p.y,"sector":best})
		used[best]+=1
		_block(blocked,p)
		start=(best+1)%9
	return {"version":VERSION,"placements":placements,"omitted":omitted}

static func sector(x: int,y: int,width: int,height: int) -> int:
	return mini(2,int(3.0*y/height))*3+mini(2,int(3.0*x/width))

static func _block(blocked: Dictionary,p: Vector2i) -> void:
	for dy in range(-2,3):
		for dx in range(-2,3):
			if absi(dx)+absi(dy)<3:
				blocked[p+Vector2i(dx,dy)]=true

# Traverse only the bounded trusted template shape, never arbitrary recursion.
static func exact(value: Variant,expected: Variant) -> bool:
	if typeof(value)!=typeof(expected):
		return false
	if expected is Dictionary:
		if value.size()!=expected.size():
			return false
		for key in expected:
			if not value.has(key) or not exact(value[key],expected[key]):
				return false
		return true
	if expected is Array:
		if value.size()!=expected.size():
			return false
		for i in range(expected.size()):
			if not exact(value[i],expected[i]):
				return false
		return true
	return value==expected
