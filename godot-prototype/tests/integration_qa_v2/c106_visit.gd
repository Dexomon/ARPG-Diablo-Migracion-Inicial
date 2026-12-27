extends SceneTree
## Isolated campaign. No checkpoint writes. Force hits only to test the real
## death signal, run ledger, reward refusal, and cleanup, not class balance.
const Forest = preload("res://scripts/integration_c/c105_forest.gd")
var errors := 0
var checks := 0

func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		push_error(message)

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var game = load("res://scenes/refuge_start.tscn").instantiate()
	game.calibrated_requested = true
	game.checkpoints_enabled = false
	game.requested_class = "cazador"
	game.profile_store.directory = "user://tests/forest-"+str(Time.get_ticks_usec())
	root.add_child(game)
	current_scene = game
	await physics_frame
	if not game.calibrated or not game.in_refuge:
		push_error("Assembled campaign required")
		quit(1)
		return
	var panel = game.dungeon_panel
	game._toggle_menu(panel)
	if "--no-forest-crypt" in OS.get_cmdline_user_args():
		check(not panel.forest.visible and not game.start_dungeon("crypt",1,true),"runtime rollback")
		check(game.start_dungeon("crypt",1) and game.dungeon_layout.version==Forest.Bridge.Generator.VERSION,"V1 retained")
	else:
		check(panel.forest.visible and not panel.forest.button_pressed,"explicit choice")
		panel.confirm()
		panel.forest.button_pressed = true
		panel.confirm()
		check(game.dungeon_run==null,"changed variant requires new confirmation")
		panel.confirm()
		check(game.dungeon_run!=null and game.dungeon_view.has_method("configure_forest"),"real menu launch")
		check(game.abandon_dungeon() and game.in_refuge,"abandon to origin")
		await process_frame
		check(not game.start_dungeon("ruins",0,true),"bad activity")
		for seed in [0,1,2,3,4,5,6,7,713,4294967295]:
			await _visit(game,seed)
		check(game.start_dungeon("crypt",0,true),"death visit")
		game.player.health.damage(game.player.health.maximum)
		game._present_defeat()
		game._choose_revive(false)
		check(game.in_refuge and game.dungeon_run==null and game._refuge_act==0,"defeat to origin")
		check(game.expedition_report_snapshot().get("status")=="defeated","defeat report")
	game.queue_free()
	await process_frame
	print("106C ",checks," checks / ",errors," failures")
	quit(1 if errors else 0)

func _visit(game, seed: int) -> void:
	game.next_difficulty = seed%4
	var level: int = game.inventory.level
	if not game.start_dungeon("crypt",seed,true):
		check(false,"pilot refused %d"%seed)
		return
	var view = game.dungeon_view
	var old: WeakRef = weakref(view)
	var run = game.dungeon_run
	var expected := Forest.preview(Forest.PILOT,seed,level,seed%4)
	check(view.map_snapshot()==expected.layout and view.wall_bodies>0,"view replay")
	check(game.dungeon_minimap._layout==expected.layout,"same minimap")
	check(run.snapshot().layout==Forest.Manifest.canonical(Forest.PILOT,seed,level,seed%4),"canonical run")
	var enemies := get_nodes_in_group("enemies")
	for enemy in enemies: enemy.set_physics_process(false)
	check(enemies.size()==expected.layout.spawns.size(),"one group of actors")
	game.player.global_position = game.dungeon_portal.global_position
	check(not game.try_dungeon_exit(),"cannot exit before combat")
	for enemy in enemies:
		if enemy.boss:
			enemy.receive_hit(enemy.health.maximum)
			var after: Dictionary = game.workshop.snapshot()
			game._on_enemy_defeated(enemy)
			check(after==game.workshop.snapshot() and run.snapshot().defeatedSpawnIds.size()==1,"replay refused")
			check(not game.try_dungeon_exit(),"guardian alone cannot unlock")
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.health.alive(): enemy.receive_hit(enemy.health.maximum)
	check(run.can_exit() and game.dungeon_portal.unlocked,"unlocked by authenticated defeats")
	var gold: int = game.workshop.wallet_gold()
	check(game.try_dungeon_exit() and not game.try_dungeon_exit(),"single completion")
	check(game.workshop.wallet_gold()==gold and run.snapshot().completed,"no second payout")
	await process_frame
	await process_frame
	check(game.in_refuge and game._refuge_act==0 and old.get_ref()==null,"release at origin")
	check(game.dungeon_run==null and not game.dungeon_minimap.visible,"clear run and minimap")
