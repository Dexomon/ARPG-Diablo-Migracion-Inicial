extends RefCounted
## Read-only deterministic decoration bridge. Does not preload B layout runtime.
const Kit=preload("res://scripts/presentation_v2/world/act_art_kit.gd")
const VERSION:="edran-world-v2-layout-1"
const BIOMES:=["forest","ash","frost","citadel","abyss"]
const CAP:=512
const TRI_CAP:=60000
const QUALITY:={"low":8,"standard":16,"high":24}
const FOREST:={"f":["vegetation","root_arch","rock","landmark","fence"],"c":["ruin","rock","root_arch","landmark"],
	"h":["building","fence","vegetation","rock"],"r":["willow","rock","ruin","landmark"],"m":["mine_beam","rock","ruin","fence"],
	"s":["ruin","landmark","rock","fence"],"l":["ruin","landmark","rock","root_arch"]}
const OTHER:={"f":["vegetation","rock","landmark","ruin"],"c":["ruin","rock","landmark","fence"],"h":["building","fence","vegetation","rock"],
	"r":["vegetation","rock","ruin","landmark"],"m":["rock","ruin","building","fence"],"s":["ruin","landmark","rock","fence"],"l":["landmark","ruin","rock","vegetation"]}
var _kit:=Kit.new()

static func _number(v:Variant)->bool:
	return (v is int or v is float) and is_finite(float(v))
static func _integer(v:Variant,lo:int,hi:int)->bool:
	return _number(v) and float(v)==floor(float(v)) and v>=lo and v<=hi
static func _floor(m:Dictionary,x:int,y:int)->bool:
	return x>=0 and y>=0 and x<int(m.width) and y<int(m.height) and m.tiles[y][x]==0
static func _point(m:Dictionary,p:Variant)->bool:
	return p is Dictionary and _integer(p.get("x"),0,int(m.width)-1) and _integer(p.get("y"),0,int(m.height)-1) and _floor(m,int(p.x),int(p.y))
static func _key(m:Dictionary,x:int,y:int)->int:
	return y*int(m.width)+x
static func _reserve(m:Dictionary,blocked:Dictionary,p:Variant,radius:int)->bool:
	if not _point(m,p): return false
	for dy in range(-radius,radius+1):
		for dx in range(-radius,radius+1):
			var x:=int(p.x)+dx
			var y:=int(p.y)+dy
			if x>=0 and y>=0 and x<int(m.width) and y<int(m.height): blocked[_key(m,x,y)]=true
	return true
static func _rank(seed:int,zone:String,id:String,x:int,y:int)->int:
	var h:=2166136261
	for b in ("%d|%s|%s|%d|%d"%[seed,zone,id,x,y]).to_utf8_buffer():
		h=((h^b)*16777619)&4294967295
	return h
static func _safe_id(value:Variant,zone:String)->bool:
	if not value is String or value.length()>128 or not value.begins_with("sector-v2/"+zone+"/"): return false
	for c in value:
		if c not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789_/-": return false
	return true
func _validate(m:Dictionary,quality:String)->Dictionary:
	var zone:Variant=m.get("zoneId")
	if m.get("version")!=VERSION or not zone is String or zone.length()!=2 or zone[0] not in "fchlrms" or zone[1] not in "01234" or not QUALITY.has(quality): return {}
	if not _integer(m.get("width"),3,256) or not _integer(m.get("height"),3,256) or not _integer(m.get("seed"),0,4294967295): return {}
	if not _number(m.get("tileSize")) or m.tileSize<4 or m.tileSize>16 or not m.get("origin") is Dictionary: return {}
	for k in ["x","y","z"]:
		if not _number(m.origin.get(k)): return {}
	if not m.get("tiles") is Array or m.tiles.size()!=int(m.height): return {}
	for row in m.tiles:
		if not row is Array or row.size()!=int(m.width): return {}
		for v in row:
			if not _integer(v,0,1): return {}
	for k in ["sectors","routes","gates","sites","packs"]:
		if not m.get(k) is Array: return {}
	if m.sectors.is_empty() or m.sectors.size()>64 or m.routes.size()>128 or m.gates.size()>64 or m.sites.size()>512 or m.packs.size()>4096: return {}
	if not m.get("guardian") is Dictionary: return {}
	var blocked:Dictionary={}
	if not _reserve(m,blocked,m.get("entrance"),3) or not _reserve(m,blocked,m.get("waypoint"),2): return {}
	for g in m.gates:
		if not _reserve(m,blocked,g,3): return {}
	for s in m.sites:
		if not _reserve(m,blocked,s,1): return {}
	if not m.guardian.is_empty() and not _reserve(m,blocked,m.guardian,3): return {}
	var route_count:=0
	for route in m.routes:
		if not route is Dictionary or not route.get("points") is Array or route.points.is_empty() or route.points.size()>2048: return {}
		var last:Dictionary={}
		for p in route.points:
			route_count+=1
			if route_count>16384 or not _reserve(m,blocked,p,1): return {}
			if not last.is_empty() and absi(int(p.x)-int(last.x))+absi(int(p.y)-int(last.y))!=1: return {}
			last=p
	var member_count:=0
	for pack in m.packs:
		if not pack is Dictionary or not pack.get("members") is Array or pack.members.size()<6 or pack.members.size()>15: return {}
		for p in pack.members:
			member_count+=1
			if member_count>16384 or not _reserve(m,blocked,p,0): return {}
	var ids:Dictionary={}
	for r in m.sectors:
		if not _point(m,r) or not _safe_id(r.get("id"),zone) or ids.has(r.id) or not _integer(r.get("w"),1,int(m.width)) or not _integer(r.get("h"),1,int(m.height)): return {}
		ids[r.id]=true
	return {"blocked":blocked}

func plan(layout:Dictionary,quality:String="standard")->Dictionary:
	var validation:=_validate(layout,quality)
	if validation.is_empty(): return {}
	var blocked:Dictionary=validation.blocked
	var occupied:Dictionary={}
	var zone:String=layout.zoneId
	var act:=int(zone[1])
	var biome:String=BIOMES[act]
	var style:=_kit.act_style(act)
	if style.is_empty(): return {}
	var tile:=float(layout.tileSize)
	var w:=int(layout.width)
	var h:=int(layout.height)
	var seed:=int(layout.seed)
	var kinds:Array=(FOREST if act==0 else OTHER)[zone[0]]
	var sectors:Array=layout.sectors.duplicate()
	sectors.sort_custom(func(a,b):return String(a.id)<String(b.id))
	var total:=0
	var tri0:=0
	var tri1:=0
	var out:Array[Dictionary]=[]
	for sector in sectors:
		var candidates:Array[Dictionary]=[]
		var x0:=int(sector.x)-floori(float(sector.w)/2.0)
		var y0:=int(sector.y)-floori(float(sector.h)/2.0)
		for y in range(maxi(0,y0),mini(h,y0+int(sector.h))):
			for x in range(maxi(0,x0),mini(w,x0+int(sector.w))):
				var key:=_key(layout,x,y)
				if _floor(layout,x,y) and not blocked.has(key) and not occupied.has(key):
					candidates.append({"x":x,"y":y,"rank":_rank(seed,zone,sector.id,x,y)})
		candidates.sort_custom(func(a,b):return a.rank<b.rank if a.rank!=b.rank else (a.y<b.y if a.y!=b.y else a.x<b.x))
		var placements:Array[Dictionary]=[]
		for p in candidates:
			if placements.size()>=int(QUALITY[quality]) or total>=CAP or tri0>=TRI_CAP: break
			if occupied.has(_key(layout,p.x,p.y)): continue
			for j in range(kinds.size()):
				var id:="art-v2/"+biome+"/"+String(kinds[(int(p.rank)+j)%kinds.size()])
				var row:=_kit.lookup(id,0)
				var reduced:=_kit.lookup(id,1)
				if row.is_empty() or reduced.is_empty() or row.walkableDecoration: continue
				var turns:=(int(p.rank)>>8)%4
				var size:=Vector2(float(row.footprint[0]),float(row.footprint[1]))
				if turns%2==1: size=Vector2(size.y,size.x)
				size+=Vector2.ONE*float(row.clearance)*2.0
				var ax:=floori(float(p.x)+0.5-(size.x*0.5+0.001)/tile)
				var bx:=floori(float(p.x)+0.5+(size.x*0.5+0.001)/tile)
				var ay:=floori(float(p.y)+0.5-(size.y*0.5+0.001)/tile)
				var by:=floori(float(p.y)+0.5+(size.y*0.5+0.001)/tile)
				var touched:Array[int]=[]
				var ok:=true
				for y in range(ay,by+1):
					for x in range(ax,bx+1):
						var key:=_key(layout,x,y)
						if not _floor(layout,x,y) or blocked.has(key) or occupied.has(key): ok=false
						else: touched.append(key)
				if not ok or tri0+int(row.triangles)>TRI_CAP: continue
				for key in touched: occupied[key]=true
				placements.append({"id":"decor-v2/%s/%s/%d-%d"%[zone,String(sector.id).get_file(),p.x,p.y],
					"kitId":id,"tileX":p.x,"tileY":p.y,"quarterTurns":turns,
					"position":{"x":float(layout.origin.x)+(float(p.x)+0.5)*tile,"y":float(layout.origin.y),"z":float(layout.origin.z)+(float(p.y)+0.5)*tile},"cells":touched})
				total+=1
				tri0+=int(row.triangles)
				tri1+=int(reduced.triangles)
				break
		out.append({"sectorId":sector.id,"placements":placements})
	return {"schema":"edran-world-placement-1","zoneId":zone,"seed":seed,"quality":quality,"biome":biome,
		"style":{"sky":style.sky,"ambient":style.ambient,"sunEnergy":style.sunEnergy,"fogDensity":style.fogDensity,"ambientReference":style.ambientReference},
		"sectors":out,"summary":{"instances":total,"triangleEstimateLod0":tri0,"triangleEstimateLod1":tri1,
			"reservedCells":blocked.size(),"occupiedCells":occupied.size(),"sectorCap":QUALITY[quality],"zoneCap":CAP,"triangleCap":TRI_CAP}}

## Returns caller-owned visuals only. Optionally select a subset of existing sector IDs.
## Replans on explicit call, never per frame. No arbitrary positions accepted from external plan.
func build(layout:Dictionary,lod:int=0,quality:String="standard",sector_ids:Array=[])->Node3D:
	if lod not in [0,1]: return null
	var result:=plan(layout,quality)
	if result.is_empty(): return null
	var available:Dictionary={}
	for sector in result.sectors: available[sector.sectorId]=true
	for id in sector_ids:
		if not id is String or not available.has(id): return null
	var stage:=Node3D.new()
	stage.name="WorldDecorationV2"
	var actual:=0
	var fallbacks:=0
	var batches:=0
	for sector in result.sectors:
		if not sector_ids.is_empty() and sector.sectorId not in sector_ids: continue
		var items:Array=[]
		for p in sector.placements:
			items.append({"id":p.id,"kitId":p.kitId,"position":Vector3(p.position.x,p.position.y,p.position.z),"quarterTurns":p.quarterTurns})
		var node:=_kit.build_sector(items,[],lod)
		if node==null:
			stage.free()
			return null
		var report:Dictionary=node.get_meta("report")
		if int(report.instances)!=items.size():
			node.free()
			stage.free()
			return null
		node.set_meta("sectorId",sector.sectorId)
		stage.add_child(node)
		actual+=int(report.instances)
		fallbacks+=int(report.fallbacks)
		batches+=int(report.batches)
	stage.set_meta("report",{"planSummary":result.summary,"actualInstances":actual,"fallbacks":fallbacks,"batches":batches,"lod":lod})
	return stage
func clear()->void:
	_kit.clear()
