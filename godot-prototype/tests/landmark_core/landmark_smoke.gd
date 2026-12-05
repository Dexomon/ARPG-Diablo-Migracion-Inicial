extends SceneTree
const Catalog:=preload("res://scripts/landmark_core/catalog.gd")
const P:=preload("res://scripts/landmark_core/planner.gd")
const Sites:=preload("res://scripts/open_world_content/catalog.gd")
const SP:=preload("res://scripts/open_world_content/planner.gd")
const R:=preload("res://scripts/region_core/region_catalog.gd")
const G:=preload("res://scripts/region_core/region_generator.gd")
var checks:=0
var fails:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok: fails+=1;printerr("FAIL ",msg)
func _initialize()->void:
	call_deferred("run")
func reachable(l:Dictionary,blocked:Dictionary)->int:
	var start:=Vector2i(l.entrance.x,l.entrance.y)
	var q:Array[Vector2i]=[start]
	var seen:Dictionary={start:true}
	var head:=0
	while head<q.size():
		var p:=q[head];head+=1
		for d in [Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]:
			var n:Vector2i=p+d
			if l.tiles[n.y][n.x]==0 and not seen.has(n) and not blocked.has(n):
				seen[n]=true;q.append(n)
	return q.size()
func run()->void:
	var ids:Dictionary={}
	var names:Dictionary={}
	var kinds:Dictionary={}
	var placed:=0
	var omitted:=0
	var maps:=0
	for r in R.list_regions():
		var rows:=Catalog.list_for_zone(r.zoneId)
		check(rows.size()==(4 if r.kind=="field" else 2),"coverage")
		for row in rows:
			check(Catalog.validate(row) and row.biome==r.biome and row.source=="proposal","record")
			check(not ids.has(row.id) and not names.has(row.name),"identity")
			check(Sites.get_site(row.id).is_empty(),"no POI duplicate")
			ids[row.id]=true;names[row.name]=true;kinds[row.kind]=true
			var mutated:=Catalog.get_landmark(row.id);mutated.footprintCells=1.0
			check(not Catalog.validate(mutated) and Catalog.get_landmark(row.id)==row,"copy/type")
		for difficulty in range(4):
			var l:=G.generate(r.zoneId,713+difficulty*173,r.minLevel,difficulty)
			var sites:=SP.plan(l,Sites.list_for_zone(r.zoneId))
			var copy:=l.duplicate(true)
			var result:=P.plan(l,sites,rows)
			check(not result.is_empty(),"valid plan")
			if result.is_empty(): continue
			maps+=1
			var reversed:=rows.duplicate();reversed.reverse()
			check(P.plan(l,sites,reversed)==result,"determinism/order")
			check(l==copy,"no mutation")
			var covered:Dictionary={}
			var blocked:Dictionary={}
			var protected:Array=[l.entrance]+l.gates+l.spawns+l.props+sites
			for p in result.placements:
				var spec:=Catalog.get_landmark(p.landmarkId)
				check(not covered.has(p.landmarkId) and spec.zoneId==r.zoneId,"unique")
				covered[p.landmarkId]=true
				check(p.width==spec.footprintCells and p.height==p.width,"footprint")
				for y in range(p.y,p.y+p.height):
					for x in range(p.x,p.x+p.width):
						var v:=Vector2i(x,y)
						check(x>0 and y>0 and x<l.width-1 and y<l.height-1 and l.tiles[y][x]==0 and not blocked.has(v),"bounds")
						for row in protected: check(absi(row.x-x)+absi(row.y-y)>=3,"buffer")
						blocked[v]=true
				placed+=1
			for id in result.omitted:
				check(not covered.has(id) and ids.has(id),"omitted id")
				covered[id]=true;omitted+=1
			check(covered.size()==rows.size(),"partition")
			check(reachable(l,blocked)==reachable(l,{})-blocked.size(),"connectivity")
			if difficulty==0:
				var bad:=sites.duplicate(true);bad[0].x=l.entrance.x;bad[0].y=l.entrance.y
				check(P.plan(l,bad,rows).is_empty(),"forged site")
				check(P.plan(l,sites,[rows[0],rows[0]]).is_empty(),"duplicate landmark")
				var malformed:=rows[0].duplicate(true);malformed.source="canon"
				check(P.plan(l,sites,[malformed]).is_empty(),"forged source")
	check(ids.size()==80 and kinds.size()==8,"total")
	check(Catalog.list_for_zone("town").is_empty() and Catalog.get_landmark("fake").is_empty(),"unknown")
	check(P.plan({},[],[]).is_empty(),"bad layout")
	print("LANDMARK: ",checks-fails,"/",checks," | ",ids.size()," landmarks | ",maps," maps | ",placed," placed | ",omitted," omitted")
	quit(int(fails>0))
