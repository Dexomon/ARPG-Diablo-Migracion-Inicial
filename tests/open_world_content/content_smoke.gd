extends SceneTree
const Cat:=preload("res://scripts/open_world_content/catalog.gd")
const Plan:=preload("res://scripts/open_world_content/planner.gd")
const Gen:=preload("res://scripts/region_core/region_generator.gd")
const Regions:=preload("res://scripts/region_core/region_catalog.gd")
var checks:=0
var failed:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		printerr("FAIL ",label)
func _initialize()->void:
	var ids:={}
	var placed:=0
	var omitted:=0
	var maps:=0
	for region in Regions.list_regions():
		var sites:=Cat.list_for_zone(region.zoneId)
		check(sites.size()==(12 if region.kind=="field" else 8),"counts")
		for s in sites:
			check(not ids.has(s.id) and Cat.get_site(s.id)==s and s.minLevel==region.minLevel and s.gateId=="","record")
			ids[s.id]=true
		for seed in [0,713,4294967295]:
			for difficulty in range(4):
				var l:=Gen.generate(region.zoneId,seed,region.minLevel,difficulty)
				var before:=l.duplicate(true)
				var original:=sites.duplicate(true)
				var r:=Plan.plan_report(l,sites)
				maps+=1
				check(not r.is_empty(),"valid report")
				check(r.placements.size()+r.omitted.size()==sites.size(),"partition")
				check(Plan.plan(l,sites)==r.placements and Plan.plan_report(l,sites)==r,"determinism")
				check(l==before and sites==original,"no mutation")
				var occupied: Array=[l.entrance]+l.gates+l.spawns+l.props
				var seen:={}
				for p in r.placements:
					check(l.tiles[p.y][p.x]==0 and p.sector==Plan.sector(p.x,p.y,l.width,l.height),"floor sector")
					check(not seen.has(p.siteId) and not Cat.get_site(p.siteId).is_empty(),"unique known")
					seen[p.siteId]=true
					for q in occupied:
						check(absi(q.x-p.x)+absi(q.y-p.y)>=3,"separation")
					occupied.append(p)
				for id in r.omitted:
					check(not seen.has(id) and not Cat.get_site(id).is_empty(),"omitted")
					seen[id]=true
				check(seen.size()==sites.size(),"exhaustive report")
				placed+=r.placements.size()
				omitted+=r.omitted.size()
	var l:=Gen.generate("f0",1,1,0)
	var sites:=Cat.list_for_zone("f0")
	var bad:=sites.duplicate(true);bad[0].minLevel=1.0
	check(Plan.plan(l,bad).is_empty(),"strict int")
	bad=sites.duplicate(true);bad[0].tags.append("fake")
	check(Plan.plan(l,bad).is_empty(),"forged tag")
	bad=sites.duplicate(true);bad.append(bad[0])
	check(Plan.plan(l,bad).is_empty(),"duplicate")
	check(Plan.plan(l,Cat.list_for_zone("f1")).is_empty(),"cross zone")
	check(Plan.plan({},sites).is_empty(),"invalid layout")
	check(Cat.list_for_zone("town").is_empty() and Cat.get_site("fake").is_empty(),"invalid catalog")
	print("OPEN_WORLD_CONTENT: ",checks-failed,"/",checks," | ",ids.size()," sites | ",maps," maps | ",placed," placed | ",omitted," omitted")
	quit(int(failed>0))
