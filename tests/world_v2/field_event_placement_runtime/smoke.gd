extends SceneTree
const Placement = preload("res://scripts/world_v2/field_event_placement_runtime/placement.gd")
const P = preload("res://scripts/integration/region_population.gd")
const G = preload("res://scripts/region_core/region_generator.gd")
var kinds := {}
var groups := 0
var tested := 0
func _initialize() -> void:
	for id in ["f0","c0","f3","m3"]:
		var z := P.Catalog.get_region(id)
		for seed in [0,7,42]:
			for difficulty in [0,3]:
				if not _case(G.generate(id,seed,z.minLevel,difficulty),z):
					printerr([id,seed,difficulty])
					quit(1)
					return
	print("174B cases=",tested," groups=",groups," kinds=",kinds)
	quit(0 if tested==24 and kinds.size()==4 else 1)

func _case(m: Dictionary,z: Dictionary) -> bool:
	var rows := P.compose(m)
	var blocked := {}
	for g in m.gates+[m.entrance]: P._reserve(blocked,P._cell(g),1)
	var sites := P.SitePlanner.plan(m,P.Sites.list_for_zone(m.zoneId))
	for site in sites: P._reserve(blocked,P._cell(site),2)
	var field: bool=z.kind=="field"
	if field:
		var stone := P.Waypoints.project_region(m,sites)
		if not stone.is_empty(): P._reserve(blocked,P._cell(stone.cell),2)
	var cap := maxi(P.FIELD_CAP if field else P.OTHER_CAP,m.spawns.size()*3)
	var limit := 10 if field else 4
	var elite: bool="élite" in z.enemyArchetypes
	var normal := Placement.filter(m,rows,rows,blocked,cap,limit,limit*14,elite)
	if normal.is_empty() or not normal.rejected.is_empty() or normal.regular+normal.eventMembers!=rows.size(): return false
	for event in normal.candidates:
		kinds[event.eventKind]=true
		groups+=1
	tested+=1
	if normal.candidates.is_empty(): return true
	var group: Dictionary=normal.candidates[0]
	var victim: Dictionary=group.members[0]
	var bad := rows.duplicate(true)
	var index := rows.find(victim)
	bad[index].x=m.gates[0].x
	bad[index].y=m.gates[0].y
	if not Placement.filter(m,bad,rows,blocked,cap,limit,140,elite).rejected.has(group.eventId): return false
	bad.remove_at(index)
	if Placement.filter(m,bad,rows,blocked,cap,limit,140,elite).rejected.get(group.eventId)!="partial": return false
	var altered := rows.duplicate(true)
	altered[index].archetype="jefe"
	if not Placement.filter(m,altered,rows,blocked,cap,limit,140,elite).rejected.has(group.eventId): return false
	blocked[P._cell(victim)]=true
	var conflict := Placement.filter(m,rows,rows,blocked,cap,limit,140,elite)
	return conflict.rejected.get(group.eventId)=="reserved" and Placement.filter(m,rows,rows,blocked,cap,limit,0,elite).eventMembers==0
