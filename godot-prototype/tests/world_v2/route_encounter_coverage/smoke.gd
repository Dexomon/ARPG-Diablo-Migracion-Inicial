extends SceneTree
const Coverage = preload("res://scripts/world_v2/route_encounter_coverage/coverage.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
var cases := 0
var totals := {}
var example := false
func _case(m: Dictionary) -> bool:
	var before := m.duplicate(true)
	var report := Coverage.analyze(m)
	if report.is_empty() or report.routes.size()!=m.gates.size() or report.visibleCount!=null: return false
	if cases==0 and (report!=Coverage.analyze(m) or not Coverage.analyze(m,[Vector2i.ZERO]).is_empty()): return false
	var taken: Dictionary=Coverage._zones(m,[]).taken
	for route in report.routes:
		for kind in ["main","alternative"]:
			var trace: Dictionary=route[kind]
			if trace.is_empty(): continue
			var key := "%d/%s"%[m.difficultyIndex,kind]
			if not totals.has(key): totals[key]={"paths":0,"safe":0,"eligible":0,"covered":0,"gaps":0,"plans":0}
			var t: Dictionary=totals[key]
			t.paths+=1
			t.eligible+=trace.steps+1-trace.safe
			t.safe+=trace.safe
			t.covered+=trace.covered
			if trace.covered+trace.safe>trace.steps+1: return false
			for gap in trace.gaps:
				t.gaps+=1
				if gap.length<Coverage.WINDOW: return false
				if not example:
					print("GAP ",m.zoneId,"/",m.seed,"/",m.difficultyIndex," ",route.gateId," ",kind," ",gap)
					example=true
				if gap.candidate.is_empty(): continue
				if gap.candidate.size()!=6: return false
				t.plans+=1
				for row in gap.candidate:
					var cell := Coverage.Fixture._pos(row)
					if taken.has(cell) or not Coverage.Fixture._floor(m,cell): return false
					taken[cell]=true
	cases+=1
	return m==before

func _initialize() -> void:
	for z in World.list_regions():
		for seed in [0,7,42]:
			for difficulty in [0,3]:
				var m := Coverage.Fixture.layout(z.id,seed,z.actIndex*14+1,difficulty)
				if not _case(m):
					printerr([z.id,seed,difficulty])
					quit(1)
					return
	print("179B ",cases," ",JSON.stringify(totals))
	quit(0 if cases==210 and totals.size()==4 and example else 1)
