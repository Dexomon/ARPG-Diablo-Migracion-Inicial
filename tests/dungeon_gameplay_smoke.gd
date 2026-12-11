extends SceneTree
const Bridge = preload("res://scripts/integration/dungeon_scene_bridge.gd")
const View = preload("res://scripts/world/dungeon_view.gd")
const Generator = preload("res://scripts/dungeons/dungeon_generator.gd")
const Combat = preload("res://scripts/combat.gd")
const Pickup = preload("res://scripts/items/pickup.gd")
var total := 0
var failures := 0
func verify(ok: bool, label: String) -> void:
	total += 1
	if ok: print("PASS: " + label)
	else:
		failures += 1
		push_error("FAIL: " + label)
func finish() -> void:
	print("DUNGEON_GAMEPLAY: ",total-failures,"/",total)
	quit(1 if failures else 0)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene = load("res://scenes/arena.tscn").instantiate()
	scene.calibrated_requested = true
	scene.requested_class = "cazador"
	scene.profile_store.directory = "user://tests/dungeon-gameplay-" + Crypto.new().generate_random_bytes(8).hex_encode()
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	var player = scene.player
	player.set_physics_process(false)
	for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
	if not scene.calibrated:
		verify(not scene.start_dungeon("crypt",1) and scene.dungeon_panel == null,"no calibrated core: no activity")
		if "--require-dungeon" in OS.get_cmdline_user_args(): verify(false,"required real core unavailable")
		finish()
		return
	verify(scene.selected_class == "cazador" and scene.dungeon_panel != null,"non-warrior calibrated character")
	var inventory = scene.inventory
	var workshop = scene.workshop
	var progress = player.progression
	var starter: Dictionary = inventory.equipment().arma
	var zone = scene._zone
	verify(not scene.start_dungeon("invalid",1) and not scene.start_dungeon("ruins",1) and not scene.start_dungeon("crypt",-2) and zone == scene._zone,"invalid and level-locked entry unchanged")
	scene._save_blocked = true
	verify(not scene.start_dungeon("crypt",713) and zone == scene._zone,"failed checkpoint prevents world change")
	scene._save_blocked = false
	Input.action_press("dungeon_select")
	await process_frame
	await process_frame
	Input.action_release("dungeon_select")
	var panel = scene.dungeon_panel
	verify(panel.panel.visible and player.inventory_open and panel.options.item_count == 3 and panel.options.is_item_disabled(1) and panel.options.is_item_disabled(2),"M opens eligible activities and gates player")
	panel.prepare = func(id): return scene.start_dungeon(id,713)
	panel.confirm()
	verify(scene.dungeon_run == null,"first click only confirms")
	panel.confirm()
	await physics_frame
	verify(scene.dungeon_run != null and not panel.panel.visible and not player.inventory_open,"second click opens actual dungeon")
	if scene.dungeon_run == null:
		finish()
		return
	var view = scene.dungeon_view
	var layout: Dictionary = scene.dungeon_layout
	var run = scene.dungeon_run
	var run_id: String = scene._run_id
	var enemies := get_nodes_in_group("enemies")
	for enemy in enemies: enemy.set_physics_process(false)
	verify(layout == Generator.generate("crypt",713,1,0),"exact canonical layout projected")
	verify(player == scene.player and inventory == scene.inventory and progress == player.progression and workshop == scene.workshop and inventory.equipment().arma == starter,"all live authorities preserved")
	verify(view.wall_bodies > 0 and view.wall_bodies < layout.width*layout.height and scene.dungeon_minimap.visible and scene.dungeon_minimap.size.x > 100 and scene.dungeon_minimap.size.y > 100,"merged walls and map")
	verify(enemies.size() == layout.spawns.size() and scene.remaining == enemies.size() and get_nodes_in_group("interactables").is_empty(),"only procedural spawns, old arena absent")
	var a := Vector2i(layout.entrance.x,layout.entrance.y)
	var b := Vector2i(layout.exit.x,layout.exit.y)
	verify(view.cell_at(player.global_position) == a and view.distance_tiles(a,b)>0,"spawn at entrance and exit connected")
	var every := true
	for spawn in layout.spawns:
		var found := false
		for enemy in enemies:
			if enemy.get_meta("dungeon_spawn_id") == spawn.id:
				found = view.cell_at(enemy.global_position) == Vector2i(spawn.x,spawn.y) and enemy.encounter_profile == scene.battle.encounter(spawn.level,layout.difficultyIndex,spawn.archetype)
		every = every and found
	verify(every,"all actual spawn positions and Balance profiles match layout")
	verify(not scene.try_dungeon_exit() and not scene.dungeon_portal.unlocked and not scene.switch_character("guerrero") and not scene.start_dungeon("crypt",1),"early exit, switch and second entry rejected")
	# Each open tile has a floor; a walkable tile beside a wall must hit
	# the wall's collision body in the expected direction.
	var wall_cell := Vector2i(-1,-1)
	var floor_cell := Vector2i(-1,-1)
	var adjacent := Vector2i.ZERO
	for y in range(1,layout.height-1):
		for x in range(1,layout.width-1):
			var c := Vector2i(x,y)
			if not view.walkable(c): continue
			for step in View.STEPS:
				if not view.walkable(c+step):
					floor_cell = c
					wall_cell = c+step
					adjacent = step
					break
			if wall_cell.x >= 0: break
		if wall_cell.x >= 0: break
	var from: Vector3 = view.tile_center(floor_cell)+Vector3(0,.5,0)
	var to: Vector3 = view.tile_center(wall_cell)+Vector3(0,.5,0)
	var ray := PhysicsRayQueryParameters3D.create(from,to,1)
	verify(not player.get_world_3d().direct_space_state.intersect_ray(ray).is_empty(),"wall has actual layer-1 collision")
	player.global_position = view.position_for({"x":floor_cell.x,"y":floor_cell.y})
	player.health.invulnerable = true
	player.set_physics_process(true)
	var key := "move_right" if adjacent.x == 1 else ("move_left" if adjacent.x == -1 else ("move_backward" if adjacent.y == 1 else "move_forward"))
	Input.action_press(key)
	for i in range(70): await physics_frame
	Input.action_release(key)
	player.set_physics_process(false)
	verify(view.cell_at(player.global_position) == floor_cell,"WASD cannot pass through wall")
	player.health.invulnerable = false
	# Verify BFS waypoint chain crosses floor tiles with strictly decreasing distance.
	var cursor := a
	var steps := 0
	var safe := true
	while cursor != b and steps < 4096:
		var waypoint: Vector3 = view.next_waypoint(view.tile_center(cursor),view.tile_center(b))
		var next: Vector2i = view.cell_at(waypoint)
		if not view.walkable(next) or view.distance_tiles(next,b) >= view.distance_tiles(cursor,b):
			safe = false
			break
		cursor = next
		steps += 1
	verify(safe and cursor == b,"BFS waypoint chain reaches exit without wall crossing")
	# A live enemy navigates around a corner (not a direct ray chase).
	var mob = enemies[0]
	var path_case := false
	for y in range(1,layout.height-1):
		if path_case: break
		for x in range(1,layout.width-1):
			var origin := Vector2i(x,y)
			if not view.walkable(origin): continue
			for dx in range(-3,4):
				if path_case: break
				for dy in range(-3,4):
					var goal := origin+Vector2i(dx,dy)
					if not view.walkable(goal): continue
					if origin.distance_to(goal)*View.TILE > 11.5: continue
					if view.distance_tiles(origin,goal) not in [3,4,5]: continue
					mob.global_position = view.tile_center(origin)+Vector3(0,.1,0)
					player.global_position = view.tile_center(goal)+Vector3(0,.1,0)
					if Combat.clear_path(mob,player): continue
					path_case = true
					break
			if path_case: break
	verify(path_case,"found obstructed pursuit geometry")
	var original_distance: int = view.distance_tiles(view.cell_at(mob.global_position),view.cell_at(player.global_position))
	mob.set_physics_process(true)
	player.health.invulnerable = true
	for i in range(360): await physics_frame
	mob.set_physics_process(false)
	player.health.invulnerable = false
	verify(view.distance_tiles(view.cell_at(mob.global_position),view.cell_at(player.global_position)) < original_distance,"real enemy follows corridor around obstruction")
	# Real death events; XP and income use the canonical core, no duplicate.
	var first = enemies[0]
	var expected_xp: float = scene.battle.xp(first.encounter_profile,inventory.level)
	var reward_id: String = first.get_meta("reward_id")
	var context: Dictionary = scene._context(reward_id,Bridge.loot_source(first.encounter_profile.archetype),first.encounter_profile.level)
	var economy = load("res://loot/economy_api.gd")
	var gain: Dictionary = economy.income_quote(context)
	var gold: int = workshop.wallet_gold()
	var old_xp: float = progress.snapshot().totalXp
	first.receive_hit(first.health.maximum)
	verify(workshop.wallet_gold() == gold+gain.gold and progress.snapshot().totalXp == old_xp+expected_xp and scene.remaining == enemies.size()-1,"real kill credited canonical gold and XP")
	var after: Dictionary = workshop.snapshot()
	scene._on_enemy_defeated(first)
	verify(workshop.snapshot() == after and scene.remaining == enemies.size()-1 and scene.session.kills == 1 and run.snapshot().defeatedSpawnIds.size() == 1,"duplicate signal can't pay or count twice")
	var report: Dictionary=scene.expedition_report_snapshot()
	verify(report.defeated==1 and report.gold==gain.gold and is_equal_approx(report.xp,expected_xp),"report counts confirmed credits only")
	var pick: Node3D
	for obj in get_nodes_in_group("interactables"):
		if obj is Pickup: pick = obj
	verify(pick != null and pick.payload.origin.encounterLevel == first.encounter_profile.level and pick.payload.origin.difficultyIndex == layout.difficultyIndex,"loot with frozen encounter parameters")
	if pick != null:
		player.global_position = pick.global_position
		var id: String = pick.payload.id
		verify(scene._interact() and inventory.bag().any(func(item): return item.id == id),"collect real dungeon loot")
	for enemy in enemies:
		if is_instance_valid(enemy) and enemy.health.alive(): enemy.receive_hit(enemy.health.maximum)
	verify(run.can_exit() and scene.dungeon_portal.unlocked and scene.remaining == 0 and scene.session.kills == enemies.size(),"one boss and all spawns unlock portal")
	player.global_position = view.position_for(layout.entrance)
	verify(not scene.try_dungeon_exit(),"remote exit rejected")
	player.global_position = scene.dungeon_portal.global_position
	scene._save_blocked = true
	verify(not scene.try_dungeon_exit() and run.can_exit(),"failed save does not consume exit")
	scene._save_blocked = false
	var before_exit_xp: float = progress.snapshot().totalXp
	var before_exit_gold: int = workshop.wallet_gold()
	var before_bag: Array = inventory.bag()
	verify(scene.try_dungeon_exit() and run.snapshot().completed and not run.can_exit(),"contact exit completes once")
	report=scene.expedition_report_snapshot()
	verify(report.status=="completed" and report.runId==run_id and report.defeated==report.total and report.gold==before_exit_gold-gold and is_equal_approx(report.xp,before_exit_xp-old_xp) and report.collected==1 and not report.completionBonus,"frozen completion report matches confirmed run earnings")
	await physics_frame
	for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
	verify(scene.dungeon_run == null and not scene.dungeon_minimap.visible and scene.remaining == 3 and scene._run_id != run_id,"return to fresh arena without old spawns")
	verify(progress.snapshot().totalXp == before_exit_xp and workshop.wallet_gold() == before_exit_gold and inventory.bag() == before_bag and inventory.equipment().arma == starter,"exit preserves real rewards and grants no second reward")
	verify(not scene.try_dungeon_exit() and not scene.abandon_dungeon(),"old expiry can't repeat")
	var saved: Dictionary = scene.profile_store.candidates()[0].profile
	verify(saved.cls == "cazador" and not saved.progression.is_empty(),"isolated class checkpoint after exit")
	# All three activity types and difficulty freeze, high-level gates.
	while inventory.level < 20:
		var state: Dictionary = progress.snapshot()
		if progress.grant("unlock-level-"+str(state.level),state.required-state.xp+0.01).is_empty(): break
	verify(inventory.level >= 20,"test level meets both activity gates")
	scene.next_difficulty = 2
	for activity in ["ruins","caverns"]:
		verify(scene.start_dungeon(activity,99),"enter "+activity)
		if scene.dungeon_run == null: break
		await physics_frame
		for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
		verify(scene.dungeon_layout.activityId == activity and scene.difficulty == 2 and scene.dungeon_layout.difficultyIndex == 2,"frozen difficulty "+activity)
		var current_run = scene.dungeon_run
		var old_run_id: String = scene._run_id
		scene.next_difficulty = 0
		verify(scene.dungeon_layout.difficultyIndex == 2 and scene.difficulty == 2,"changing next difficulty doesn't reroll "+activity)
		if activity == "ruins":
			var elite = null
			for enemy in get_nodes_in_group("enemies"):
				if enemy.encounter_profile.archetype == "élite": elite = enemy; break
			verify(elite != null,"ruins includes canonical elite")
			if elite != null:
				var elite_id: String = elite.get_meta("reward_id")
				var elite_context: Dictionary = scene._context(elite_id,"élite",elite.encounter_profile.level)
				var expected_gold: int = economy.income_quote(elite_context).gold
				var elite_gold: int = workshop.wallet_gold()
				elite.receive_hit(elite.health.maximum)
				verify(workshop.wallet_gold() == elite_gold+expected_gold and scene.reward_issuer.has_receipt(elite_id),"elite canonical source and frozen difficulty")
		if activity == "caverns":
			player.health.damage(player.health.maximum)
			verify(not player.health.alive() and not scene.try_dungeon_exit(),"dead player cannot exit")
		var xp_before: float = progress.snapshot().totalXp
		var gold_before: int = workshop.wallet_gold()
		verify(scene.abandon_dungeon() and not current_run.snapshot().completed and scene._run_id != old_run_id,"abandon without completion "+activity)
		verify(progress.snapshot().totalXp == xp_before and workshop.wallet_gold() == gold_before and player.health.alive(),"no abandon reward, revived in fresh arena "+activity)
		scene.next_difficulty = 2
		await physics_frame
		for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
	var expected: Dictionary = progress.snapshot()
	var expected_receipts: Array = progress.export_state().receipts
	var expected_inventory: Dictionary = inventory.export_state()
	var expected_workshop: Dictionary = workshop.snapshot()
	var profile_root: String = scene._profile_root
	root.remove_child(scene)
	scene.queue_free()
	var reloaded = load("res://scenes/arena.tscn").instantiate()
	reloaded.calibrated_requested = true
	reloaded.requested_class = "cazador"
	reloaded.profile_store.directory = profile_root
	root.add_child(reloaded)
	current_scene = reloaded
	await physics_frame
	reloaded.player.set_physics_process(false)
	for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
	var loaded: Dictionary = reloaded.player.progression.snapshot()
	var exact := true
	for field in ["level","phase","paragonRank","required","receiptCount"]: exact = exact and loaded[field] == expected[field]
	# Godot JSON roundtrip can round at the final double precision digits.
	verify(reloaded.calibrated and reloaded.selected_class == "cazador" and exact and absf(loaded.xp-expected.xp)<1e-9 and absf(loaded.totalXp-expected.totalXp)<1e-9 and reloaded.player.progression.export_state().receipts == expected_receipts,"fresh scene restores level, XP to 1e-9 and exact receipts")
	verify(reloaded.inventory.export_state() == expected_inventory and reloaded.workshop.snapshot() == expected_workshop,"fresh scene has exact persisted inventory and wallet")
	finish()
