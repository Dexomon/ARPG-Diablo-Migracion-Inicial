extends SceneTree
const B = preload("res://scripts/world_v2/rift_guardian_pool/guardians.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed rift_guardian_pool")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var ids := {}
	var total := 0
	for act in 5:
		var id: String=B.Phases.Ecology.guardian("l"+str(act)).creatureId
		ids[id]=true
		for seed in 20:
			var ctx := {"activityType":"rift","cls":"guerrero","level":70,"difficultyIndex":3,"unlockedTorment":0,
				"highestRift":0,"tier":0,"stones":0,"seed":seed,"runId":"guard"}
			var spec := "dungeon-variant/%d/%s"%[act,["crypt","ruins","caverns"][seed%3]]
			var c := B.Stages.Rooms.Layouts.generate(spec,seed,70,3)
			var stage := B.Stages.project(c,B.Stages.Rift.Catalog.entry_quote(ctx),0,0,0)
			var row := B.project(c,stage,id,[70])
			if row.is_empty() or row.confirmedPhases!=[70]: return false
			if not B.project(c,stage,id,[70,70]).is_empty() or not B.project(c,stage,"other",[]).is_empty(): return false
			if not B.project(c,stage,id,[],[stage.guardianSlot]).is_empty(): return false
			total+=1
	print("119B guardians=",ids.size()," arenas=",total)
	return total==100 and ids.size()==5
