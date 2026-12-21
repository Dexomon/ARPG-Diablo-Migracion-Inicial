extends SceneTree
## Integration test of the actual Arena, not a stand-alone village model.
var checks := 0
var errors := 0
func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		errors += 1
		push_error("FAIL: "+label)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var game = load("res://scenes/refuge_start.tscn").instantiate()
	game.checkpoints_enabled = false
	root.add_child(game)
	current_scene = game
	await physics_frame
	verify(game.calibrated and game.in_refuge,"assembled calibrated refuge")
	if not game.calibrated or not game.in_refuge: quit(1); return
	game.player.global_position = game.RefugeView.LOCATIONS.world+Vector3.UP*.1
	verify(game._start_region("f0",713),"actual field entry")
	if game.region_journey==null: quit(1); return
	_visit(game,"f0")
	if errors>0: quit(1); return
	var gate: Dictionary = game.region_layout.gates.filter(func(g):return g.toZone=="c0")[0]
	game.player.global_position = game.region_view.position_for(gate)
	if not game._travel_region("c0"):
		game._travel_region("c0")
	verify(game.region_journey.zone()=="c0","reciprocal cave arrival")
	if game.region_journey.zone()!="c0": quit(1); return
	_visit(game,"c0")
	if errors>0: quit(1); return
	# Defeat is an explicit modal even in the field; no automatic charge.
	var player = game.player
	var equipment: Dictionary = game.inventory.equipment()
	var old_gold: int = game.workshop.wallet_gold()
	var old_xp: float = player.progression.snapshot().totalXp
	var last_zone = game.region_journey
	player.health.damage(player.health.current)
	game._present_defeat()
	verify(game._defeat_panel.panel.visible and paused and not player.health.alive(),"modal pauses before paid revival")
	verify(not equipment.is_empty(),"starter equipment")
	if equipment.is_empty(): quit(1); return
	for item in equipment.values():
		verify(game.inventory.condition_book.condition(item.id)==100,"no charge before confirmation")
	game._defeat_panel._here.pressed.emit()
	verify(not paused and player.health.alive() and game.region_journey==last_zone,"paid revival preserves field and resumes")
	for item in equipment.values():
		verify(game.inventory.condition_book.condition(item.id)==90,"one charge per equipped piece")
	game._defeat_panel._here.pressed.emit()
	for item in equipment.values():
		verify(game.inventory.condition_book.condition(item.id)==90,"hidden button cannot charge twice")
	verify(game.workshop.wallet_gold()==old_gold and player.progression.snapshot().totalXp==old_xp and game.inventory.equipment()==equipment,"no rewards or item mutation on revival")
	player.health.invulnerable = false
	player.health.damage(player.health.current)
	game._present_defeat()
	game._defeat_panel._home.pressed.emit()
	verify(game.in_refuge and game.region_journey==null and player.health.alive() and not paused,"free return after modal decision")
	for item in equipment.values():
		verify(game.inventory.condition_book.condition(item.id)==90,"free return leaves condition")
	player.global_position = game.refuge_view.LOCATIONS.smith+Vector3.UP*.1
	verify(game._interact(),"physical smith interaction")
	for item in equipment.values():
		verify(game.inventory.condition_book.condition(item.id)==100,"smith repairs held pieces")
	verify(game.workshop.wallet_gold()==old_gold,"repair is free")
	# Let real UI deferred callbacks and queued nodes drain while their owners live.
	await process_frame
	game._close_panels()
	await process_frame
	current_scene = null
	game.queue_free()
	await process_frame
	await process_frame
	print("GODOT-141A live village/defeat ",checks-errors,"/",checks)
	quit(int(errors>0))

func _visit(game, zone: String) -> void:
	verify(game.region_journey.zone()==zone and is_instance_valid(game._village_sign),zone+" actual sign")
	if not is_instance_valid(game._village_sign): return
	var player = game.player
	var sign: Vector3 = game._village_sign.global_position
	verify(game.region_view.walkable(game.region_view.cell_at(sign)),zone+" sign on traversable tile")
	player.global_position = sign+Vector3.UP*.1
	var origin: Vector3 = player.global_position
	verify(game._near_village() and not game._near_waypoint(),zone+" reachable sign outside gate priority")
	# Deliberately try during combat action. No transition.
	player.attack_timer = 1
	verify(not game._enter_village() and not is_instance_valid(game._village),zone+" blocked during attack")
	player.attack_timer = 0
	# Clear any real nearby members, do not forge population or defeat receipts.
	for attempt in 4:
		if game._road_safe(): break
		game._tick_region_population(0.0,true)
		for enemy in get_nodes_in_group("enemies"):
			if enemy.get_parent()==game._zone and enemy.health.alive() and enemy.global_position.distance_to(origin)<12.0:
				enemy.receive_hit(enemy.health.current)
	verify(game._road_safe(),zone+" legal cleared approach")
	if not game._road_safe(): return
	var field = game._zone
	var journey = game.region_journey
	var population: Dictionary = game.region_population_snapshot()
	var explored: Dictionary = journey.exploration().duplicate(true)
	var xp: float = player.progression.snapshot().totalXp
	var gold: int = game.workshop.wallet_gold()
	var old_camera: float = game.camera.size
	verify(game._interact() and is_instance_valid(game._village),zone+" enter with E action")
	if not is_instance_valid(game._village): return
	var annex = game._village
	verify(not field.visible and field.process_mode==Node.PROCESS_MODE_DISABLED and not game.region_map.visible and not player.active,zone+" combat and map suspended")
	verify(annex.contact()!=-2 and player.global_position.distance_to(annex.to_global(game.Village.SPAWN))<.01,zone+" local spawn")
	verify(not game._begin_field_return(),zone+" cannot use fast travel from village")
	for row in annex._people:
		if row.speaker>=0:
			player.global_position = annex.to_global(row.actor.position)
			verify(annex.contact()==row.speaker,zone+" real resident contact")
			game._village_talk.prepare(annex.caption(),annex.line(row.speaker),annex.history(),annex.roads())
			game._toggle_menu(game._village_talk)
			verify(paused and game._village_talk.panel.visible,zone+" dialogue pauses")
			game._close_panels()
			break
	player.global_position = annex.to_global(game.Village.EXIT)
	verify(annex.contact()==-2,zone+" local exit contact")
	game._leave_village()
	verify(not is_instance_valid(game._village) and field.visible and field.process_mode==Node.PROCESS_MODE_PAUSABLE and player.active and game.region_map.visible,zone+" restores field")
	verify(player.global_position.distance_to(origin)<.01 and is_equal_approx(game.camera.size,old_camera),zone+" exact position and zoom restored")
	verify(game.region_journey==journey and journey.exploration()==explored and game.region_population_snapshot().remaining==population.remaining,zone+" journey/visibility/remaining conserved")
	verify(game.workshop.wallet_gold()==gold and player.progression.snapshot().totalXp==xp,zone+" visit has no reward")
