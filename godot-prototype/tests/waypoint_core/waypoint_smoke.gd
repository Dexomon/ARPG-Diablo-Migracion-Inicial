extends SceneTree
const C:=preload("res://scripts/waypoint_core/catalog.gd")
const P:=preload("res://scripts/waypoint_core/projection.gd")
const M:=preload("res://scripts/waypoint_core/destinations.gd")
const R:=preload("res://scripts/region_core/region_catalog.gd")
const G:=preload("res://scripts/region_core/region_generator.gd")
const W:=preload("res://scripts/world_core/world_catalog.gd")
const L:=preload("res://scripts/landmark_core/catalog.gd")
const S:=preload("res://scripts/open_world_content/catalog.gd")
const SP:=preload("res://scripts/open_world_content/planner.gd")
const LP:=preload("res://scripts/landmark_core/planner.gd")
const Travel:=preload("res://scripts/world_core/world_travel.gd")
const Refuge:=preload("res://scripts/world/refuge_view.gd")
var checks:=0
var failed:=0
var layouts:=0
var omitted:=0
var near:=0
var compact:=0
var reserved_samples:=0
var max_road:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		if failed<=30: printerr("FAIL ",label)
func pos(r:Dictionary)->Vector2i: return Vector2i(r.x,r.y)
func dist(a:Vector2i,b:Vector2i)->int: return absi(a.x-b.x)+absi(a.y-b.y)
func reachable(layout:Dictionary,start:Vector2i)->Dictionary:
	var q:Array[Vector2i]=[start];var seen:Dictionary={start:0};var head:=0
	while head<q.size():
		var p:=q[head];head+=1
		for d in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]:
			var n:Vector2i=p+d
			if n.x>0 and n.y>0 and n.x<layout.width-1 and n.y<layout.height-1 and layout.tiles[n.y][n.x]==0 and not seen.has(n):
				seen[n]=seen[p]+1;q.append(n)
	return seen
func verify_layout(m:Dictionary,deep:bool)->void:
	layouts+=1
	var sites:=SP.plan(m,S.list_for_zone(m.zoneId))
	var extra:Array=[]
	if deep:
		var landmarks:=LP.plan(m,sites,L.list_for_zone(m.zoneId))
		for lm in landmarks.get("placements",[]):
			for y in range(lm.y,lm.y+lm.height):
				for x in range(lm.x,lm.x+lm.width): extra.append({"x":x,"y":y})
		reserved_samples+=1
	var p:=P.project_region(m,sites,extra)
	check(not p.is_empty(),"placement "+m.zoneId+"/"+str(m.seed))
	if p.is_empty(): omitted+=1;return
	var cell:=pos(p.cell)
	var s:=9.0 if m.zoneId.begins_with("f") else 6.0
	check(p.waypointId=="waypoint/"+m.zoneId and p.zoneId==m.zoneId and p.seed==m.seed and p.layoutVersion==m.version,"stable identity")
	check(p.position=={"x":(cell.x+.5-m.width*.5)*s,"y":0.0,"z":(cell.y+.5-m.height*.5)*s},"position")
	var flood:=reachable(m,pos(m.entrance))
	check(flood.has(cell),"reachable")
	for d in [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]: check(flood.has(cell+d),"free arrival cross")
	var compact_used:=false
	for r in [m.entrance]+m.gates+m.spawns:
		check(dist(cell,pos(r))>=3,"gate/spawn clearance")
		if dist(cell,pos(r))<4: compact_used=true
	for r in m.props+sites:
		check(dist(cell,pos(r))>=2,"prop/site clearance")
		if dist(cell,pos(r))<3: compact_used=true
	if compact_used: compact+=1
	for r in extra: check(dist(cell,pos(r))>=2,"landmark footprint reserve")
	check(p.roadDistanceCells>=0 and p.roadDistanceCells<=6,"road distance")
	max_road=maxi(max_road,p.roadDistanceCells)
	if p.nearSiteId!="":
		near+=1
		var site:=S.get_site(p.nearSiteId)
		check(site.kind!="secret" and site.zoneId==m.zoneId,"visible reference")
		for row in sites:
			if row.siteId==p.nearSiteId: check(reachable(m,pos(row))[cell]<=12,"near POI BFS")
	if deep:
		var other:=sites.duplicate(true);other.reverse()
		extra.reverse()
		check(P.project_region(m,other,extra)==p,"repeat/order invariance")
		var copy:=p.duplicate(true);p.cell.x=0
		check(P.project_region(m,sites,extra)==copy,"defensive")
func authority()->Dictionary:
	return {"characterId":"qa/profile","revision":2,"currentZone":"f0","discoveredZoneIds":["town","f0","c0","f1"],"unlockedWaypointIds":["waypoint/town","waypoint/f0","waypoint/c0","waypoint/f1"],"availableWaypointIds":["waypoint/town","waypoint/f1"],"destinationReasons":{},"atWaypointId":"waypoint/f0","actorAlive":true,"inCombat":false,"travelBlocked":false,"canReturn":true,"returnReason":"","channelState":"idle","channelRemainingMs":0,"channelReason":""}
func row(model:Dictionary,id:String)->Dictionary:
	for r in model.destinations:
		if r.waypoint.id==id:return r
	return {}
func auth_tests()->void:
	var a:=authority();var view:=M.project(a)
	check(view.destinations.size()==36 and view.returnAllowed and row(view,"waypoint/f1").allowed,"allowed provider")
	check(not row(view,"waypoint/f0").allowed and not row(view,"waypoint/c0").allowed and row(view,"waypoint/c0").unlocked,"v1 secondary restricted")
	check(not row(view,"waypoint/f2").allowed and not row(view,"waypoint/f2").discovered,"undiscovered")
	var b:=a.duplicate(true);b.atWaypointId=""
	view=M.project(b);check(view.returnAllowed and not row(view,"waypoint/f1").allowed,"return without contact; travel requires contact")
	for flag in ["inCombat","travelBlocked","actorAlive"]:
		b=a.duplicate(true);b[flag]=flag!="actorAlive"
		view=M.project(b);check(not view.returnAllowed and not row(view,"waypoint/f1").allowed,"safety "+flag)
	b=a.duplicate(true);b.channelState="channeling";b.channelRemainingMs=1500
	view=M.project(b);check(view.channelRemainingMs==1500 and not view.returnAllowed and not row(view,"waypoint/f1").allowed,"channel by provider")
	b=a.duplicate(true);b.channelState="cancelled";b.channelReason="Canal cancelado por daño."
	view=M.project(b);check(view.channelReason==b.channelReason,"damage status")
	b=a.duplicate(true);b.availableWaypointIds=["waypoint/town"];b.destinationReasons={"waypoint/f1":"Campaña bloqueada"}
	view=M.project(b);check(not row(view,"waypoint/f1").allowed and row(view,"waypoint/f1").reason=="Campaña bloqueada","campaign authority")
	b=a.duplicate(true);b.currentZone="c0";b.atWaypointId="waypoint/c0"
	view=M.project(b);check(not view.returnAllowed and not row(view,"waypoint/f1").allowed,"secondary no travel")
	b=a.duplicate(true);b.currentZone="crypt";b.atWaypointId="";b.travelBlocked=true
	view=M.project(b);check(not view.returnAllowed and not row(view,"waypoint/f1").allowed,"dungeon lock")
	var invalid:Array=[]
	b=a.duplicate(true);b.revision=2.0;invalid.append(b)
	b=a.duplicate(true);b.unlockedWaypointIds.append("waypoint/f2");invalid.append(b)
	b=a.duplicate(true);b.availableWaypointIds.append("waypoint/c0");invalid.append(b)
	b=a.duplicate(true);b.availableWaypointIds.append("waypoint/f2");invalid.append(b)
	b=a.duplicate(true);b.atWaypointId="waypoint/f1";invalid.append(b)
	b=a.duplicate(true);b.discoveredZoneIds.append("town");invalid.append(b)
	b=a.duplicate(true);b.channelState="idle";b.channelRemainingMs=200;invalid.append(b)
	b=a.duplicate(true);b["extra"]=true;invalid.append(b)
	for bad in invalid: check(M.project(bad).is_empty(),"invalid provider")
	view=M.project(a);view.destinations[0].waypoint.name="changed"
	check(M.project(a).destinations[0].waypoint.name!="changed","view defensive")
	var t:=Travel.new();check(t.configure("qa") and t.commit_travel(t.quote_travel("f0","gate","a")) and t.commit_travel(t.quote_travel("c0","gate","b")),"core travel")
	check(not t.can_travel("town","waypoint") and not t.can_travel("f0","waypoint"),"no change to frozen WorldTravel")
func _initialize()->void:
	call_deferred("_run")
func _run()->void:
	var ids:Dictionary={}
	for w in C.list_waypoints():
		check(not ids.has(w.id) and W.get_zone(w.zoneId).name==w.zoneName and C.get_waypoint(w.id)==w,"catalog")
		check(w.destinationSupported==(w.kind in ["hub","field"]),"v1 policy")
		if w.referenceId!="": check(L.get_landmark(w.referenceId).zoneId==w.zoneId,"landmark reference")
		ids[w.id]=true
	check(ids.size()==36 and C.for_zone("i0").is_empty() and C.get_waypoint("waypoint/f5").is_empty(),"36 points")
	var hub:=P.project_town()
	check(hub.position=={"x":0.0,"y":0.0,"z":0.0} and hub.waypointId==C.HUB_ID,"hub")
	for id in Refuge.LOCATIONS: check(Refuge.LOCATIONS[id].distance_to(Vector3.ZERO)>=4,"no hub portal")
	var refuge:=Refuge.new();root.add_child(refuge)
	await physics_frame;await physics_frame
	var sphere:=SphereShape3D.new();sphere.radius=0.85
	var query:=PhysicsShapeQueryParameters3D.new();query.shape=sphere;query.transform=Transform3D(Basis.IDENTITY,Vector3(0,1,0));query.collision_mask=1
	check(refuge.get_world_3d().direct_space_state.intersect_shape(query).is_empty(),"v1 hub actual static collider clearance")
	refuge.free()
	for region in R.list_regions():
		for seed_value in [0,42,713,999,4294967295]:
			for diff in range(4):
				var m:=G.generate(region.zoneId,seed_value,region.minLevel if diff%2==0 else region.maxLevel,diff)
				verify_layout(m,seed_value==42 and diff==0)
	var m:=G.generate("f0",42,1,0);var sites:= SP.plan(m,S.list_for_zone("f0"))
	var bad:=m.duplicate(true);bad.width=1000000
	check(P.project_region(bad,sites).is_empty(),"invalid layout")
	var altered:=sites.duplicate(true);altered[0].x=0
	check(P.project_region(m,altered).is_empty(),"wall site")
	altered=sites.duplicate(true);altered.append(altered[0])
	check(P.project_region(m,altered).is_empty(),"duplicate site")
	check(P.project_region(m,sites,[{"x":0,"y":0}]).is_empty(),"bad reserved cell")
	var many:Array=[];many.resize(257)
	check(P.project_region(m,sites,many).is_empty(),"reservation cap")
	var no_sites:=P.project_region(m,[])
	check(not no_sites.is_empty() and no_sites.nearSiteId=="","road fallback")
	auth_tests()
	print("WAYPOINT_CORE ",checks-failed,"/",checks," | ",layouts," layouts | ",omitted," omitted | ",compact," compact | ",near," near POI | ",reserved_samples," landmark-reserved | maxRoad=",max_road," | ",failed," failures")
	quit(0 if failed==0 else 1)
