extends SceneTree
const B = preload("res://scripts/world_v2/rift_stage_candidates/stages.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed rift_stage_candidates")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var count := 0
	for spec in B.Variants.Data.DATA:
		var ctx := {"activityType":"rift","cls":"guerrero","level":70,"difficultyIndex":3,"unlockedTorment":0,
			"highestRift":0,"tier":0,"stones":0,"seed":42,"runId":"stage"}
		var q := B.Rift.Catalog.entry_quote(ctx)
		var c := B.Rooms.Layouts.generate(spec.id,42,70,3)
		var run := B.Rift.new()
		if not run.configure(ctx,q.receiptId,0): return false
		if not B.project(c,q,0,64,64).is_empty() or not B.project(c,q,0,511,0).is_empty(): return false
		var registered := 0
		for i in 5:
			var view := B.project(c,q,i,registered,0)
			if view.is_empty() or view.exit!=view.returnPath.front() or view.returnPath.back()!=c.layout.entrance: return false
			if run.register_spawn(view.guardianSlot.id,"jefe",true): return false
			for group in view.groups:
				for s in group.slots:
					if not run.register_spawn(s.id,s.archetype,false): return false
					registered+=1
			for group in view.groups:
				for s in group.slots:
					if not run.record_defeat(s.id,registered): return false
			if run.snapshot().guardianReady:
				if not run.register_spawn(view.guardianSlot.id,"jefe",true) or not run.record_defeat(view.guardianSlot.id,registered+1): return false
				count+=1
				break
	print("118B guardian completions=",count)
	return count==15
