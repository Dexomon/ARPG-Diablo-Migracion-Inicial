extends "res://scripts/presentation_v2/landmark_act1/landmark_kit.gd"
## Generalization of 043D, retains same authored geometry and validator.
var _act:=-1
func load_manifest(path:String,act:int)->void:
	_data={}
	_act=act
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
	if raw is Dictionary and raw.get("schema")=="edran-landmark-kit-1" and int(raw.get("act",-1))==act: _data=raw
func zone_ids()->Array[String]:
	var out:Array[String]=[]
	for p in ["f","c","h","r","m","s","l"]: out.append(p+str(_act))
	return out
func catalog(zone:String)->Array:
	var out:Array=[]
	if zone not in zone_ids(): return out
	for r in _data.get("rows",[]):
		if r.zoneId==zone: out.append(r.duplicate(true))
	return out
func plan(layout:Dictionary,occupied_cells:Array=[])->Dictionary:
	if layout.get("zoneId") not in zone_ids() or occupied_cells.size()>65536: return {}
	# Pinned 024D validator: identical fail-closed Chebyshev reserves; not B authority.
	var valid:Dictionary=_bridge._validate(layout,"standard")
	if valid.is_empty(): return {}
	var blocked:Dictionary=valid.blocked
	var w:=int(layout.width)
	var h:=int(layout.height)
	var occupied:Dictionary={}
	for cell in occupied_cells:
		if not Bridge._integer(cell,0,w*h-1): return {}
		occupied[int(cell)]=true
	var candidates:Array[Dictionary]=[]
	for sector in layout.sectors:
		var x0:=int(sector.x)-floori(float(sector.w)/2.0)
		var y0:=int(sector.y)-floori(float(sector.h)/2.0)
		for y in range(maxi(0,y0),mini(h,y0+int(sector.h))):
			for x in range(maxi(0,x0),mini(w,x0+int(sector.w))):
				if Bridge._floor(layout,x,y) and not blocked.has(y*w+x):
					candidates.append({"x":x,"y":y,"sector":sector.id})
	var placements:Array[Dictionary]=[]
	var omitted:Array[String]=[]
	var half:float=(2.5+.35+.001)/float(layout.tileSize)
	for r in catalog(layout.zoneId):
		var ranked:Array[Dictionary]=[]
		for c in candidates:
			ranked.append(c.merged({"rank":_rank("%d|%s|%s|%d|%d"%[int(layout.seed),r.id,c.sector,c.x,c.y])}))
		ranked.sort_custom(func(a,b):
			if a.rank!=b.rank: return a.rank<b.rank
			if a.y!=b.y: return a.y<b.y
			if a.x!=b.x: return a.x<b.x
			return String(a.sector)<String(b.sector))
		var placed:=false
		for p in ranked:
			var ok:=true
			for a in placements:
				if maxi(absi(int(a.x)-int(p.x)),absi(int(a.y)-int(p.y)))<3: ok=false
			if not ok: continue
			var cells:Array[int]=[]
			for y in range(floori(float(p.y)+.5-half),floori(float(p.y)+.5+half)+1):
				for x in range(floori(float(p.x)+.5-half),floori(float(p.x)+.5+half)+1):
					var k:=y*w+x
					if not Bridge._floor(layout,x,y) or blocked.has(k) or occupied.has(k): ok=false
					else: cells.append(k)
			if not ok: continue
			for k in cells: occupied[k]=true
			placements.append({"id":r.id,"x":p.x,"y":p.y,"sectorId":p.sector,"quarterTurns":(int(p.rank)>>8)%4,"cells":cells,
				"position":Vector3(float(layout.origin.x)+(float(p.x)+.5)*float(layout.tileSize),float(layout.origin.y),float(layout.origin.z)+(float(p.y)+.5)*float(layout.tileSize))})
			placed=true
			break
		if not placed: omitted.append(r.id)
	return {"zoneId":layout.zoneId,"placements":placements,"omitted":omitted,"reservedCells":blocked.size(),"occupiedCells":occupied.keys()}
