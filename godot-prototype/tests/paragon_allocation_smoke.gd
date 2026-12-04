extends SceneTree
const Progression = preload("res://scripts/progression/progression.gd")
const Allocation = preload("res://scripts/progression/paragon_allocation.gd")
const Profile = preload("res://scripts/character/character_profile.gd")
var checks := 0
var failures := 0
func verify(ok: bool, label: String) -> void:
	checks += 1
	if ok: print("PASS: " + label)
	else:
		failures += 1
		push_error("FAIL: " + label)
func finish() -> void:
	print("PARAGON_ALLOCATION: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var progress = Progression.new()
	var alloc = Allocation.new(progress)
	verify(alloc.available() == 0 and not alloc.assign("ofensiva"),"locked before 70")
	var xp := 0.
	for level in range(1,70): xp += progress._required(level,0)
	for rank in range(12): xp += progress._required(70,rank)
	verify(not progress.grant("test-level70",xp).is_empty() and progress.snapshot().paragonRank == 12,"rank budget fixture")
	verify(alloc.available() == 12 and alloc.assign("ofensiva",10) and alloc.assign("defensiva",2),"allocate exactly earned points")
	var before: Dictionary = alloc.snapshot()
	verify(not alloc.assign("dominio") and not alloc.assign("bad",1) and not alloc.assign("utilidad",-1) and alloc.snapshot() == before,"invalid allocations atomic")
	before.ofensiva = 100
	verify(alloc.snapshot().ofensiva == 10,"defensive copy")
	var next = Allocation.new(progress)
	var wire: Dictionary = JSON.parse_string(JSON.stringify(alloc.snapshot()))
	verify(next.restore_state(wire) and next.snapshot() == alloc.snapshot(),"restore normalizes JSON numbers")
	wire.ofensiva = 11
	verify(not Allocation.new(progress).restore_state(wire),"overspending rejects")
	verify(alloc.reset() and alloc.available() == 12 and not alloc.reset(),"free respec no point creation")
	var scene = load("res://scenes/arena.tscn").instantiate()
	scene.calibrated_requested = true
	scene.checkpoints_enabled = false
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	if not scene.calibrated:
		verify(scene.paragon_panel == null,"missing core keeps Paragon UI disabled")
		finish()
		return
	scene.player.set_physics_process(false)
	for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
	var prog = scene.player.progression
	xp = 0.
	for level in range(1,70): xp += prog._required(level,0)
	for rank in range(12): xp += prog._required(70,rank)
	verify(not prog.grant("live-70",xp).is_empty(),"live rank grant")
	verify(scene.paragon_panel != null and scene.paragon_panel.title.text.contains("12 puntos libres"),"panel synced to rank")
	var before_stats: Dictionary = scene.player.stat_preview.effective
	var core = load("res://balance/curves.gd")
	verify(scene.paragon.assign("ofensiva",10) and absf(scene.player.stat_preview.effective.additive-before_stats.additive-core.bonus("ofensiva",10))<1e-10,"offensive points use canonical curve")
	var hp: int = scene.player.health.current
	verify(scene.paragon.assign("defensiva",2) and scene.player.health.current == hp and scene.player.health.maximum > roundi(before_stats.health),"defensive points change max HP without heal")
	verify(scene.paragon_panel.title.text.contains("0 puntos libres") and scene.paragon_panel.buttons.ofensiva[0].disabled,"UI denies overspend")
	var saved := Profile.capture(prog,scene.inventory,scene.workshop,0,scene.paragon)
	var restored: Dictionary = Profile.reconstruct(JSON.parse_string(JSON.stringify(saved,"",false,true)),scene.loot_bridge,scene.equipment_stats,"test-restore")
	verify(not restored.is_empty() and restored.paragon.snapshot() == scene.paragon.snapshot(),"profile preserves assignments")
	verify(scene.paragon.reset() and absf(scene.player.stat_preview.effective.additive-before_stats.additive)<1e-10,"respec recalculates live stats")
	finish()
