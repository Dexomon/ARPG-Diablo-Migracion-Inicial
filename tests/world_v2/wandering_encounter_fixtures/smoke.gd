extends SceneTree
const Wandering = preload("res://scripts/world_v2/wandering_encounter_fixtures/wandering.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
func _initialize() -> void:
	var entries := 0
	var kinds := {}
	var acts := {}
	for act in 5:
		var id := "f"+str(act)
		for seed in [0,42]:
			var m := Fixture.layout(id,seed,act*14+1,0)
			var req := [{"eventId":"event/"+id+"/00","eventKind":"wandering_boss","memberCount":1},
				{"eventId":"event/"+id+"/01","eventKind":"guarded_chest","memberCount":5}]
			var sites: Array=m.sites.map(func(row): return row.siteId)
			var result := Wandering.project(m,m.level,0,req,6,sites,[])
			if result.is_empty() or result.runtimeEnabled:
				quit(1)
				return
			var ids := {}
			for entry in result.entries:
				var path: Array=entry.trip.approach.duplicate()
				path.reverse()
				if path.is_empty() or path!=entry.trip["return"] or ids.has(entry.id) or entry.sourceRef!=entry.id:
					quit(1)
					return
				ids[entry.id]=true
				acts[act]=true
				kinds[entry.kind]=true
				entries+=1
			if seed==0 and not Wandering.project(m,m.level,0,req+req,12,sites,[]).is_empty():
				quit(1)
				return
	print("099B acts=",acts.size()," entries=",entries," kinds=",kinds)
	quit(0 if acts.size()==5 and kinds.has("wandering_boss") and kinds.has("guarded_chest") else 1)
