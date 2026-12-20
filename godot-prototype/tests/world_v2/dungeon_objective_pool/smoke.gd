extends SceneTree
const Pool = preload("res://scripts/world_v2/dungeon_objective_pool/objectives.gd")
var errors := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		errors += 1
		push_error(label)

func _initialize() -> void:
	for id in Pool.STORIES:
		var entry := Pool.describe(id)
		var layout := Pool.Registry.canonical(id,42,70,2)
		var preview := Pool.preview(id,42,70,2)
		check(not preview.is_empty(),id)
		if preview.is_empty():
			continue
		var reversed: Array = preview.route.duplicate(true)
		reversed.reverse()
		check(preview.returnRoute==reversed and not preview.travelAllowed,"return")
		var run := Pool.Run.new()
		check(run.configure(layout,id),"start")
		check(Pool.progress(id,42,70,2,id+"-other",run.snapshot()).is_empty(),"different run")
		var progress := Pool.progress(id,42,70,2,id,run.snapshot())
		if entry.kind=="relic":
			check(progress.is_empty() and not entry.supported and preview.targets.is_empty(),"unsupported")
			continue
		check(progress.get("current")==0,"initial")
		var boss: String = layout.spawns.back().id
		check(run.record_defeat(boss),"guardian")
		progress = Pool.progress(id,42,70,2,id,run.snapshot())
		check(progress.get("objectiveMet")== (entry.kind=="guardian") and not run.can_exit(),"early guardian")
		var forged := run.snapshot()
		forged.defeatedSpawnIds.append(boss)
		check(Pool.progress(id,42,70,2,id,forged).is_empty(),"duplicate")
		for spawn in layout.spawns:
			if not spawn.boss:
				check(run.record_defeat(spawn.id),"clear")
		check(run.complete(),"finish")
		progress = Pool.progress(id,42,70,2,id,run.snapshot())
		check(progress.get("objectiveMet")==true and progress.get("completed")==true,"resolution")
	check(Pool.describe("unknown").is_empty(),"unknown")
	quit(1 if errors else 0)
