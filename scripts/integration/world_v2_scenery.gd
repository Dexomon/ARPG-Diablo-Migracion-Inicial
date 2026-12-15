extends RefCounted
## A owns actual placement: the B index protects all canonical members,
## routes, gates, waypoints, guardians and sites; D owns visual planning.
const Reservations=preload("res://scripts/world_v2/reservation_index/reservation_index.gd")
const Pilot=preload("res://scripts/presentation_v2/v2_scenic_import_pilot/pilot.gd")
const Scenic=preload("res://scripts/presentation_v2/world_v2_scenic_adapter/adapter.gd")
const PROP_CAP:=36
const SURFACE_CAP:=72
const SITE_LIMIT:=3
const PUBLIC_KINDS:=["camp","shrine","watchtower","ruin","shelter","entrance","enclave"]
const KINDS:=["vegetation","rock","ruin","landmark"]

static func plan(raw:Dictionary,projection:Dictionary)->Dictionary:
	if projection.get("ok")!=true or projection.get("safeHub",false) or projection.get("layout",{}).get("zoneId")!=raw.get("zoneId"):return {}
	var zone:String=raw.zoneId
	if not Scenic.ZONES.has(zone):return {}
	var index:=Reservations.build(raw,[],true)
	if index.is_empty():return {}
	var free:=Reservations.free_cells(index)
	var approved:Dictionary={}
	for cell in free:approved[cell]=true
	var biome:String=Scenic.ZONES[zone]
	var props:Array=[]
	var surfaces:Array=[]
	var visible:Array=[]
	var chosen:Array[Rect2i]=[]
	var occupied:Dictionary={}
	for site in projection.sitePlacements:
		if site.kind not in PUBLIC_KINDS:continue
		visible.append(site.siteId)
		var at:=Vector2i(site.x,site.y)
		var placed:=0
		var site_cells:Array[Vector2i]=[]
		for y in range(at.y-8,at.y+9):
			for x in range(at.x-8,at.x+9):
				var cell:=Vector2i(x,y)
				if approved.has(cell) and cell.distance_squared_to(at)<=64:site_cells.append(cell)
		site_cells.sort_custom(func(a:Vector2i,b:Vector2i)->bool:
			var x:=posmod(("%s/%d/%d/%d"%[site.siteId,raw.seed,a.x,a.y]).hash(),2147483647)
			var y:=posmod(("%s/%d/%d/%d"%[site.siteId,raw.seed,b.x,b.y]).hash(),2147483647)
			return a.y<b.y or (a.y==b.y and a.x<b.x) if x==y else x<y)
		for cell in site_cells:
			if props.size()>=PROP_CAP or placed>=SITE_LIMIT:break
			var kind:String=KINDS[posmod(("%s/%d/%d"%[site.siteId,cell.x,cell.y]).hash(),KINDS.size())]
			var asset_id:="art-v2/"+biome+"/"+kind
			if not Scenic.ART.has(asset_id):continue
			var turn:=posmod((site.siteId+str(cell)).hash(),4)
			var rect:=Scenic.footprint(cell,Scenic.ART[asset_id],float(projection.tileSize),turn)
			if not Reservations.query(index,rect).ok or chosen.any(func(other):return other.intersects(rect)):continue
			var mesh_path:String=Scenic.ROOT+Scenic.ART[asset_id].files[1]
			if not ResourceLoader.exists(mesh_path,"Mesh"):continue
			chosen.append(rect)
			props.append({"confirmed":true,"id":"scenery/"+str(props.size()),"siteId":site.siteId,"siteVisible":true,"siteCell":at,"cell":cell,"assetId":asset_id,"lod":1,"quarterTurn":turn})
			placed+=1
		var painted:=0
		for cell in site_cells:
			if surfaces.size()>=SURFACE_CAP or painted>=6:break
			if occupied.has(cell) or chosen.any(func(rect):return rect.has_point(cell)):continue
			occupied[cell]=true
			surfaces.append({"confirmed":true,"visible":true,"cell":cell})
			painted+=1
	return Pilot.plan(projection,visible,approved,props,surfaces,func(rect):return Reservations.query(index,rect))

static func build(plan_data:Dictionary)->Node3D:
	return Pilot.build(plan_data)
