extends SceneTree
const E:=preload("res://scripts/map_expansion_content/expanded_map.gd")
const Gen:=preload("res://scripts/region_core/region_generator.gd")
const RV:=preload("res://scripts/region_core/region_validator.gd")
const W:=preload("res://scripts/world_core/world_catalog.gd")
const Sites:=preload("res://scripts/open_world_content/catalog.gd")
const Landmarks:=preload("res://scripts/landmark_core/catalog.gd")
const Content:=preload("res://scripts/encounter_core/encounter_content.gd")
const Pop:=preload("res://scripts/integration/region_population.gd")
const Elite:=preload("res://scripts/campaign_encounter_core/overlay.gd")
const EliteCatalog:=preload("res://scripts/campaign_encounter_core/catalog.gd")
const DIRS:=[Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
var checks:=0
var failed:=0
var maps:=0
var timings:Array[float]=[]
var stats:Dictionary={}
var context:=""
var layouts_by_zone:Dictionary={}
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		if failed<=60: printerr("FAIL ",context,": ",label)
func pos(row:Dictionary)->Vector2i:
	return Vector2i(row.x,row.y)
func rect(row:Dictionary)->Rect2i:
	return Rect2i(row.x,row.y,row.width,row.height)
func walk(m:Dictionary,p:Vector2i)->bool:
	return p.x>0 and p.y>0 and p.x<m.width-1 and p.y<m.height-1 and m.tiles[p.y][p.x]==0
func distance(a:Vector2i,b:Vector2i)->int:
	return absi(a.x-b.x)+absi(a.y-b.y)
func flood(m:Dictionary,points:Array)->Dictionary:
	var q:Array[Vector2i]=[]
	var d:Dictionary={}
	for p in points:
		if not d.has(p):
			d[p]=0
			q.append(p)
	var head:=0
	while head<q.size():
		var p:=q[head]
		head+=1
		for delta in DIRS:
			var n:Vector2i=p+delta
			if walk(m,n) and not d.has(n):
				d[n]=d[p]+1
				q.append(n)
	return d
func count(tiles:Array)->int:
	var floor_count:=0
	for row in tiles:
		for cell in row:
			if cell==0: floor_count+=1
	return floor_count
func record(zone:String,ratio:int,dist:int,area:int,annex_spawn:int,annex_site:int)->void:
	if not stats.has(zone): stats[zone]={"minRatio":ratio,"maxRatio":ratio,"maxDistance":dist,"minArea":area,"maxArea":area,"minAnnexSpawns":annex_spawn,"minAnnexSites":annex_site}
	var s:Dictionary=stats[zone]
	s.minRatio=mini(s.minRatio,ratio)
	s.maxRatio=maxi(s.maxRatio,ratio)
	s.maxDistance=maxi(s.maxDistance,dist)
	s.minArea=mini(s.minArea,area)
	s.maxArea=maxi(s.maxArea,area)
	s.minAnnexSpawns=mini(s.minAnnexSpawns,annex_spawn)
	s.minAnnexSites=mini(s.minAnnexSites,annex_site)
func layout_check(z:String,seed_value:int,level:int,difficulty:int,deep:bool)->void:
	context="%s/%d/%d/%d"%[z,seed_value,level,difficulty]
	var start:=Time.get_ticks_usec()
	var m:=E.generate(z,seed_value,level,difficulty)
	timings.append(float(Time.get_ticks_usec()-start)/1000.0)
	check(not m.is_empty(),"generated")
	if m.is_empty(): return
	maps+=1
	check(m.version==E.VERSION and m.size()==23 and m.zoneId==z and m.seed==seed_value and m.level==level and m.difficultyIndex==difficulty,"header")
	check(m.width<=128 and m.height<=64 and m.width*m.height<=8192 and m.width>0 and m.height>0,"limits")
	check(m.tiles.size()==m.height and m.tileSize=={"town":3,"f0":9,"c0":6}[z],"scale")
	var all_tiles_ok:=true
	for y in range(m.height):
		if m.tiles[y].size()!=m.width: all_tiles_ok=false;break
		for x in range(m.width):
			var val:Variant=m.tiles[y][x]
			if typeof(val)!=TYPE_INT or val not in [0,1] or ((x==0 or x==m.width-1 or y==0 or y==m.height-1) and val!=1): all_tiles_ok=false
	check(all_tiles_ok,"matrix shape/tile types/wall border")
	var floors:=count(m.tiles)
	var seen:=flood(m,[pos(m.entrance)])
	check(seen.size()==floors,"all floors one component")
	var points:Dictionary={}
	var kinds:Dictionary={}
	var sources:Array[Vector2i]=[]
	for key in ["entrance","gates","spawns","props","hubPlaces","sites","landmarks","features"]:
		var rows:Array=[m.entrance] if key=="entrance" else m[key]
		for row in rows:
			var p:=pos(row)
			check(walk(m,p) and not points.has(p),"unique floor point "+key)
			check(seen.has(p),"reachable "+key)
			points[p]=true
			kinds[p]=key
			if key!="props": sources.append(p)
	var clearance:=3 if z!="town" else 2
	var separation:=true
	for key in ["sites","landmarks","features"]:
		for row in m[key]:
			for p in points:
				if p!=pos(row) and distance(p,pos(row))<clearance: separation=false
	check(separation,"POI clearance")
	var gate_dests:=W.list_neighbors(z)
	check(m.gates.size()==gate_dests.size(),"all gates")
	for i in range(m.gates.size()):
		var gate:Dictionary=m.gates[i]
		check(gate.toZone==gate_dests[i] and gate.gateId==W.get_gate(z,gate.toZone).id and W.get_gate(gate.toZone,z).id==W.get_gate(z,gate.toZone).returnGateId,"canonical gate and return")
	var spawn_sep:=true
	for i in range(m.spawns.size()):
		var p:=pos(m.spawns[i])
		for arrival in [m.entrance]+m.gates:
			if distance(p,pos(arrival))<4: spawn_sep=false
		for j in range(i):
			if distance(p,pos(m.spawns[j]))<2: spawn_sep=false
	check(spawn_sep,"spawn clearance")
	var route_ids:= {}
	var pair:Dictionary={}
	var access:Array=[]
	for route in m.routes:
		check(not route_ids.has(route.id) and route.points.size()>=2 and route.points.size()<=256,"route ID and cap")
		route_ids[route.id]=true
		var cells:= {}
		var prev:=Vector2i(-1,-1)
		for k in range(route.points.size()):
			var p:=pos(route.points[k])
			check(walk(m,p) and not cells.has(p) and not points.has(p),"free route cell")
			if k>0: check(distance(prev,p)==1,"cardinal step")
			cells[p]=true
			prev=p
		if route.kind in ["primary","alternate"]: pair[route.kind]=route
		elif route.kind=="access": access.append(route)
	check(pair.size()==2,"route pair present")
	if pair.size()==2:
		var a:Array=pair.primary.points
		var b:Array=pair.alternate.points
		check(a[0]==b[0] and a[-1]==b[-1] and pair.primary.pairId==pair.alternate.pairId and not pair.primary.pairId.is_empty(),"same endpoints and pair")
		var middle:Dictionary={}
		for i in range(1,a.size()-1): middle[pos(a[i])]=true
		var disjoint:=true
		for i in range(1,b.size()-1):
			if middle.has(pos(b[i])): disjoint=false
		check(disjoint,"independent interior paths")
	var covered:Dictionary={}
	var districts:Dictionary={}
	for district in m.districts:
		var r:=rect(district)
		check(r.position.x>=1 and r.position.y>=1 and r.end.x<m.width and r.end.y<m.height and r.size.x>0 and r.size.y>0 and not districts.has(district.id),"district scope and ID")
		districts[district.id]=r
		for y in range(r.position.y,r.end.y):
			for x in range(r.position.x,r.end.x):
				var p:=Vector2i(x,y)
				if covered.has(p): check(false,"district overlap")
				covered[p]=district.id
	var covered_all:=true
	for p in seen:
		if not covered.has(p): covered_all=false
	check(covered_all,"all floor assigned to district")
	var all_ids:= {}
	var groups_annex:=0
	for encounter in m.encounters:
		check(districts.has(encounter.districtId) and not encounter.baseSpawnIds.is_empty(),"encounter district")
		var r:Rect2i=districts[encounter.districtId]
		if r.position.x>=m.source.width-1: groups_annex+=1
		for id in encounter.baseSpawnIds:
			check(not all_ids.has(id),"unique encounter member")
			all_ids[id]=encounter.districtId
	var grouped:bool=m.spawns.size()==all_ids.size()
	for spawn in m.spawns:
		if all_ids.get(spawn.id,"")!=covered.get(pos(spawn),""): grouped=false
	check(grouped,"all original members grouped by district")
	var baseline:=2500
	var annex_spawns:=0
	var annex_sites:=0
	if z=="town":
		check(m.source=={"version":"edran-refuge-1","width":0,"height":0} and m.spawns.is_empty() and m.encounters.is_empty() and m.sites.is_empty() and m.landmarks.is_empty() and m.props.is_empty(),"safe hub")
		var hub_ids:Array=[]
		for h in m.hubPlaces: hub_ids.append(h.id)
		check(hub_ids==E.HUB_PLACES and "training" not in hub_ids,"preserve services and admin separation")
		check(m.districts.size()==6 and m.features.size()==6 and access.is_empty(),"hub content")
		check(m.origin=={"x":-m.width*m.tileSize*.5,"y":0.0,"z":-m.height*m.tileSize*.5},"hub origin")
	else:
		var base:=Gen.generate(z,seed_value,level,difficulty)
		baseline=count(base.tiles)*m.tileSize*m.tileSize
		var bw:int=base.width
		check(m.source=={"version":"edran-region-1","width":base.width,"height":base.height} and m.width>bw and m.height==base.height,"source")
		check(m.origin=={"x":-base.width*m.tileSize*.5,"y":0.0,"z":-base.height*m.tileSize*.5},"origin anchored v1")
		check(m.gates==base.gates and m.entrance==base.entrance and m.props==base.props,"preserve gates/arrival/props")
		var retained:=true
		for y in range(base.height):
			for x in range(base.width):
				if base.tiles[y][x]==0 and m.tiles[y][x]!=0: retained=false
		check(retained,"all v1 floors kept")
		check(m.spawns.size()==base.spawns.size(),"population exact")
		for i in range(m.spawns.size()):
			var s:Dictionary=m.spawns[i]
			var old:Dictionary=base.spawns[i]
			if s.x>=bw: annex_spawns+=1
			check(s.id==old.id and s.archetype==old.archetype and s.level==old.level,"identity and profile")
			if i<ceili(base.spawns.size()*.5): check(s==old,"first half retained")
		check(annex_spawns==floori(base.spawns.size()*.5) and groups_annex>=3,"annex populated in different districts")
		var site_ids:Array=[]
		var known_sites:Array=[]
		for site in m.sites:
			site_ids.append(site.siteId)
			if site.x>=bw: annex_sites+=1
			check(site.sector==mini(2,int(3.0*site.y/m.height))*3+mini(2,int(3.0*site.x/m.width)),"site sector")
		for site in Sites.list_for_zone(z): known_sites.append(site.id)
		check(site_ids==known_sites and annex_sites>0 and annex_sites<m.sites.size(),"site identity and distribution")
		var landmark_ids:Array=[]
		var known_landmarks:Array=[]
		for lm in m.landmarks:
			landmark_ids.append(lm.landmarkId)
		for lm in Landmarks.list_for_zone(z): known_landmarks.append(lm.id)
		check(landmark_ids==known_landmarks,"all landmark IDs")
		check(m.districts.size()==15 and m.features.size()>=6 and m.features.size()<=16 and m.hubPlaces.is_empty(),"region content budget")
		check(access.size()==2,"2 access routes")
		if access.size()==2:
			check(access[0].points[0].x<bw and access[1].points[0].x<bw and access[0].points[0].y<base.height/2 and access[1].points[0].y>=base.height/2,"separate core accesses")
			check(access[0].points[-1]==pair.primary.points[0] and access[1].points[-1]==pair.primary.points[-1],"connect to both ends")
		if deep:
			check(E.from_region(base)==m and E.authority_layout(m)==base and RV.validate(base),"v1 roundtrip")
			var content:=Content.compose(base)
			var members:=Pop.compose(base)
			check(content.size()==m.spawns.size() and members.size()==m.spawns.size()*(3 if z=="f0" else 2),"authority and wings")
			var mapped:= {}
			for s in m.spawns: mapped[s.id]=s
			for member in members:
				var p:Dictionary=mapped[member.baseId]
				check(walk(m,pos(p)) and absf(member.offsetX)<m.tileSize*.5 and absf(member.offsetZ)<m.tileSize*.5,"member within projected cell")
			var enabled:Array[String]=[]
			for entry in EliteCatalog.list_for_zone(z): enabled.append(entry.creatureId)
			var a:Dictionary={"characterId":"test","activeCharacterId":"test","campaignId":"campaign","activeCampaignId":"campaign","objectiveId":"camp-0-elites","progress":0,"revision":0,"bindings":[],"unavailableBaseIds":[],"blockedCells":[],"enabledCreatureIds":enabled,"defeatReceipts":{}}
			var offer:=Elite.quote(base,a)
			check(offer.get("allowed",false) and offer.placements.size()==3,"v1 elite reservations")
			if offer.get("allowed",false):
				for placement in offer.placements: check(mapped.has(placement.baseSpawnId),"elite base mapped by ID")
			check(Elite.quote(m,a).is_empty(),"v2 cannot replace v1 authority")
	var dist:=flood(m,sources)
	var max_distance:=0
	for d in dist.values(): max_distance=maxi(max_distance,d)
	check(dist.size()==floors and max_distance<=24,"coverage BFS <=24 cells")
	var area:int=floors*m.tileSize*m.tileSize
	var ratio:=floori(1000.0*area/baseline)
	check(ratio>=1700 and ratio<=2400,"walkable ratio target")
	record(z,ratio,max_distance,area,annex_spawns,annex_sites)
	if deep:
		var measured:=E.metrics(m)
		check(measured.get("walkableAreaM2",-1)==area and measured.get("areaRatioPermille",-1)==ratio and measured.get("maxFeatureDistanceCells",-1)==max_distance and measured.get("floorCells",-1)==floors,"independent metrics agree")
		check(E.validate(m) and E.generate(z,seed_value,level,difficulty)==m,"strict validation/determinism")
	if seed_value==42 and difficulty==0: layouts_by_zone[z]=m
func invalid_and_copies()->void:
	context="invalid and copies"
	for z in ["bad","f1","i0","r0",""]:
		check(E.generate(z,0,1,0).is_empty(),"unsupported")
	for seed_value in [-1,4294967296]:
		check(E.generate("f0",seed_value,1,0).is_empty(),"seed invalid")
	for level in [0,15,71]:
		check(E.generate("c0",1,level,0).is_empty(),"level invalid")
	for difficulty in [-1,4]:
		check(E.generate("town",1,1,difficulty).is_empty(),"difficulty invalid")
	var m:Dictionary=layouts_by_zone.f0
	var pristine:=E.generate("f0",m.seed,m.level,m.difficultyIndex)
	check(E.validate(m),"pristine valid")
	var variations:Array=[]
	var a:=m.duplicate(true);a.version="edran-region-1";variations.append(a)
	a=m.duplicate(true);a.width=2000000000;variations.append(a)
	a=m.duplicate(true);a.level=float(m.level);variations.append(a)
	a=m.duplicate(true);a.seed=-1;variations.append(a)
	a=m.duplicate(true);a.tiles[0][0]=0;variations.append(a)
	a=m.duplicate(true);a.tiles[1][1]=1.0;variations.append(a)
	a=m.duplicate(true);a.tiles[0].append(0);variations.append(a)
	a=m.duplicate(true);a.gates[0].x=0;variations.append(a)
	a=m.duplicate(true);a.spawns[1]=a.spawns[0].duplicate(true);variations.append(a)
	a=m.duplicate(true);a.routes[0].points[1]=a.routes[0].points[0].duplicate(true);variations.append(a)
	a=m.duplicate(true);a.sites[0].x=a.spawns[0].x;a.sites[0].y=a.spawns[0].y;variations.append(a)
	a=m.duplicate(true);a.origin.x+=9.0;variations.append(a)
	a=m.duplicate(true);a.encounters[0].baseSpawnIds.append(a.encounters[0].baseSpawnIds[0]);variations.append(a)
	a=m.duplicate(true);a.features[0]["reward"]=true;variations.append(a)
	a=m.duplicate(true);a.districts[0].width=0;variations.append(a)
	a=m.duplicate(true);a["extra"]=true;variations.append(a)
	a=m.duplicate(true);a.sites.resize(10000);variations.append(a)
	for altered in variations:
		check(not E.validate(altered) and E.metrics(altered).is_empty() and E.authority_layout(altered).is_empty(),"reject tamper")
	check(m==pristine,"input untouched")
	var source:=E.authority_layout(m)
	var frozen:=source.duplicate(true)
	var expanded:=E.from_region(source)
	expanded.spawns[0].x=0
	check(source==frozen and m==pristine and E.from_region(source)==m,"defensive spawn/copy")
	source.tiles[0][0]=0
	check(E.from_region(source).is_empty(),"reject tampered source")
	check(E.from_region(Gen.generate("r0",42,1,0)).is_empty(),"unsupported v1")
	check(E.authority_layout(layouts_by_zone.town).is_empty(),"no fabricated town v1")
	seed(942)
	var first:=randi()
	var second:=randi()
	seed(942)
	check(randi()==first,"rng oracle")
	E.generate("c0",123,14,3)
	check(randi()==second,"global RNG preserved")
func _json_match(value:Variant,expected:Variant)->bool:
	if typeof(expected) in [TYPE_INT,TYPE_FLOAT]:
		return typeof(value) in [TYPE_INT,TYPE_FLOAT] and is_finite(float(value)) and float(value)==float(expected)
	if typeof(value)!=typeof(expected): return false
	if expected is Dictionary:
		if value.size()!=expected.size(): return false
		for k in expected:
			if not value.has(k) or not _json_match(value[k],expected[k]): return false
		return true
	if expected is Array:
		if value.size()!=expected.size(): return false
		for i in range(expected.size()):
			if not _json_match(value[i],expected[i]): return false
		return true
	return value==expected
func fixtures()->void:
	context="fixtures"
	for z in E.ZONES:
		var path:="res://docs/world/fixtures/expanded-%s-42.json"%z
		var raw:=FileAccess.get_file_as_string(path)
		var parsed:Variant=JSON.parse_string(raw)
		check(typeof(parsed)==TYPE_DICTIONARY and parsed.has("layout") and parsed.has("metrics"),"JSON fixture format "+z)
		if not parsed is Dictionary or not parsed.has("layout"): continue
		var m:=E.generate(z,42,1,0)
		check(_json_match(parsed.layout,m) and _json_match(parsed.metrics,E.metrics(m)),"fixture exact regenerated")
		check(not E.validate(parsed.layout),"JSON is not typed authority")
		check(E.validate(m),"regenerate typed fixture")
func _initialize()->void:
	var seeds:Array[int]=[0,1,2,3,4,5,6,7,8,9,42,713,999,4294967295]
	var rng:=RandomNumberGenerator.new()
	rng.seed=456710
	for i in range(50): seeds.append(rng.randi())
	# Hub geometry fixed; seed/level/difficulty domain still preserved.
	for s in [0,42,4294967295]:
		for d in range(4): layout_check("town",s,70 if d==3 else 1,d,true)
	for z in ["f0","c0"]:
		for s in seeds:
			for d in range(4):
				layout_check(z,s,14 if d%2 else 1,d,s in [0,42,713,4294967295])
		print("ZONE ",z," ",stats.get(z,{})," checks ",checks," failed ",failed)
	invalid_and_copies()
	fixtures()
	timings.sort()
	print("MAP_EXPANSION: %d/%d | %d layouts | %d failed"%[checks-failed,checks,maps,failed])
	print("STATS ",JSON.stringify(stats))
	print("CPU generation ms median=%.3f p95=%.3f (headless, no GPU)"%[timings[timings.size()/2],timings[mini(timings.size()-1,ceili(timings.size()*.95)-1)]])
	quit(0 if failed==0 else 1)
