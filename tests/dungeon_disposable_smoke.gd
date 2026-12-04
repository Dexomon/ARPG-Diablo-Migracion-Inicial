extends SceneTree
var total := 0
var failures := 0
func verify(ok: bool, label: String) -> void:
	total += 1
	if ok: print("PASS: "+label)
	else:
		failures += 1
		push_error("FAIL: "+label)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	if "--no-save" not in OS.get_cmdline_user_args():
		push_error("Require --no-save")
		quit(1)
		return
	var scene = load("res://scenes/arena.tscn").instantiate()
	scene.calibrated_requested = true
	scene.requested_class = "arcanista"
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	var p = scene.player
	p.set_physics_process(false)
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	verify(scene.calibrated and not scene._save_allowed,"disposable session")
	if not scene.calibrated:
		quit(1)
		return
	verify(scene.start_dungeon("crypt",333),"enter without checkpoint")
	if scene.dungeon_run == null:
		quit(1)
		return
	await physics_frame
	var old_run = scene.dungeon_run
	var before: float = p.progression.snapshot().totalXp
	for mob in get_nodes_in_group("enemies"):
		mob.set_physics_process(false)
		mob.receive_hit(mob.health.maximum)
	verify(old_run.can_exit() and p.progression.snapshot().totalXp > before,"earned progress without save")
	p.global_position = scene.dungeon_portal.global_position
	for i in range(5):
		if scene.dungeon_run == null: break
		Input.action_press("interact")
		await process_frame
		await process_frame
		Input.action_release("interact")
		await process_frame
	verify(scene.dungeon_run == null and old_run.snapshot().completed and p == scene.player and p.character_class == "arcanista","actual E input exits without losing live character")
	verify(p.progression.snapshot().totalXp > before and not scene._save_allowed,"earned XP preserved in same no-save session")
	print("DUNGEON_DISPOSABLE: ",total-failures,"/",total)
	quit(1 if failures else 0)
