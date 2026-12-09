extends SceneTree
const Presentation = preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
const Catalog = preload("res://scripts/encounter_core/creature_catalog.gd")
var checks := 0
var failures := 0

func verify(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _count(node: Node) -> int:
	var total := 1
	for child in node.get_children():
		total += _count(child)
	return total

func _run() -> void:
	var api := Presentation.new()
	var rows := Catalog.list_creatures()
	verify(rows.size() == 79, "catalog")
	var families := {}
	for creature in rows:
		var previous := ""
		for lod in [0, 1]:
			var row := api.lookup(creature.id, lod)
			verify(not row.is_empty(), "lookup " + creature.id)
			if row.is_empty():
				continue
			verify(row.creatureId == creature.id and row.requestedLod == lod, "identity")
			verify(row.triangles > 0 and row.bounds.min.size() == 3 and row.bounds.max.size() == 3, "metadata")
			if not row.boss:
				families[row.family] = true
			var copy := row.duplicate(true)
			row.bounds.min[0] = 999
			verify(api.lookup(creature.id, lod).bounds.min[0] == copy.bounds.min[0], "defensive copy")
			if copy.resourcePath == previous:
				continue
			previous = copy.resourcePath
			var visual := api.build_preview(creature.id, lod)
			verify(visual != null and not visual.get_meta("fallback", true), "import " + creature.id)
			if visual == null:
				continue
			root.add_child(visual)
			var animation := Presentation.animation_player(visual)
			for semantic in Presentation.CLIPS:
				var clip := Presentation.clip_name(animation, semantic)
				verify(clip != &"", creature.id + " " + semantic)
				if clip != &"":
					verify(animation.get_animation(clip).length > 0.0, "length")
					animation.play(clip)
					animation.advance(0.1)
			visual.free()
	verify(families.size() == 22, "22 families")
	verify(api.lookup("invalid", 0).is_empty() and api.lookup("forest-wolf", 2).is_empty(), "reject")
	var missing := func(_path: String) -> bool: return false
	verify(api.resolve("forest-wolf", 0, missing).is_empty(), "missing")
	var fallback := api.build_preview("forest-wolf", 0, missing)
	verify(fallback != null and fallback.get_meta("fallback", false), "fallback")
	if fallback != null:
		fallback.free()
	var high_only := func(path: String) -> bool: return not path.ends_with("-lod1.gltf")
	var alternate := api.resolve("forest-wolf", 1, high_only)
	verify(alternate.get("actualLod", -1) == 0 and alternate.get("requestedLod", -1) == 1, "LOD alternate")
	var roster: Array[String] = ["forest-wolf", "forest-wolfdark", "forest-archer", "forest-treant",
		"forest-cultist", "ash-scorp", "ash-bat", "ash-ogre", "frost-frostwolf", "frost-wraith",
		"citadel-knight", "abyss-lavaImp", "forest-slime", "ash-archerS", "ash-mage"]
	for size in [32, 64, 128]:
		var group := Node3D.new()
		root.add_child(group)
		var baseline := Performance.get_monitor(Performance.OBJECT_NODE_COUNT)
		var memory_before := OS.get_static_memory_usage()
		var start := Time.get_ticks_usec()
		for i in range(size):
			var visual := api.build_preview(roster[i % roster.size()], 1)
			verify(visual != null and not visual.get_meta("fallback", true), "horde import")
			if visual != null:
				group.add_child(visual)
				visual.position = Vector3(float(i % 16) * 3.0, 0.0, floorf(float(i) / 16.0) * 3.0)
				verify(Presentation.play_preview(visual, "walk"), "horde clip")
		await process_frame
		var elapsed := float(Time.get_ticks_usec() - start) / 1000.0
		var draw: Variant = null
		if DisplayServer.get_name() != "headless":
			draw = Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)
		print("CREATURE_HORDE ", JSON.stringify({"actors": size, "loadPlusFrameMs": elapsed,
			"nodes": _count(group), "memoryDeltaBytes": OS.get_static_memory_usage() - memory_before,
			"drawCalls": draw, "display": DisplayServer.get_name()}))
		verify(group.get_child_count() == size, "group size")
		group.free()
		await process_frame
		verify(Performance.get_monitor(Performance.OBJECT_NODE_COUNT) <= baseline + 1, "cleanup")
	print("CREATURE_PRESENTATION ", checks - failures, "/", checks)
	quit(0 if failures == 0 else 1)
