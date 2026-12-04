extends SceneTree
const Bridge = preload("res://scripts/integration/region_scene_bridge.gd")
const View = preload("res://scripts/world/region_view.gd")
const Pickup = preload("res://scripts/items/pickup.gd")
var checks := 0
var failures := 0
func verify(ok: bool, caption: String) -> void:
	checks += 1
	if ok: print("PASS: "+caption)
	else:
		failures += 1
		push_error("FAIL: "+caption)
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	var scene = load("res://scenes/refuge_start.tscn").instantiate()
	scene.checkpoints_enabled = false
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	verify(scene.calibrated and scene.in_refuge and scene.region_panel != null,"actual refuge with world map")
	var player = scene.player
	var probe = Bridge.new()
	verify(probe.configure("test-world",713,0),"isolated travel authority")
	var prepared: Dictionary = probe.prepare("f0",1,scene.battle)
	var forged := prepared.duplicate(true)
	forged.arrival.x += 1
	verify(not probe.commit(forged,1,scene.battle) and probe.zone() == "town","mutated arrival rejected atomically")
	verify(probe.commit(prepared,1,scene.battle) and not probe.commit(prepared,1,scene.battle),"travel receipt cannot replay")
	for index in range(5):
		var meta := Bridge.Catalog.get_region("f%d" % index)
		verify(Bridge.eligible(meta.zoneId,meta.minLevel) and not Bridge.eligible(meta.zoneId,meta.minLevel-1),"technical act threshold %d" % (index+1))
	var inv = scene.inventory
	var workshop = scene.workshop
	verify(not scene._start_region("f0",713),"remote entry rejected")
	scene._toggle_menu(scene.region_panel)
	scene.region_panel._cards[0].pressed.emit()
	scene.region_panel._cards[0].pressed.emit()
	verify(scene.in_refuge and paused,"map inspection cannot teleport")
	scene._close_panels()
	player.global_position = scene.RefugeView.LOCATIONS.world+Vector3(0,.1,0)
	await physics_frame
	verify(scene._interact() and paused and scene.region_panel.panel.visible and scene.region_panel._can_enter,"physical refuge world gate opens paused map")
	scene.region_panel._cards[1].pressed.emit()
	verify(scene.in_refuge and scene.region_panel._message.text.contains("bloqueado"),"Act II blocked by level")
	scene.region_panel._cards[0].pressed.emit()
	verify(scene.in_refuge,"first click confirms entry")
	scene.region_panel._cards[0].pressed.emit()
	await physics_frame
	verify(not scene.in_refuge and not paused and scene.region_journey != null and scene.region_layout.zoneId == "f0","Act I physical entry starts region")
	if scene.region_journey == null: quit(1); return
	var journey = scene.region_journey
	var layout: Dictionary = scene.region_layout.duplicate(true)
	var gate: Dictionary = layout.gates.filter(func(g):return g.toZone=="town")[0]
	verify(scene.region_view.cell_at(player.global_position) == Vector2i(gate.x,gate.y),"arrival is reciprocal town gate")
	verify(scene.region_map.visible and not scene.refuge_map.visible and scene.remaining == layout.spawns.size(),"physical enemies and minimap")
	verify(scene.region_view.wall_bodies > 0 and scene.region_view.distance_tiles(Vector2i(gate.x,gate.y),Vector2i(layout.entrance.x,layout.entrance.y)) >= 0,"geometry/collision and shared pathfinding")
	verify(not scene.switch_character("cazador") and not scene.start_dungeon("crypt") and not scene._go_refuge(),"no teleport into other activities")
	for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
	var enemy = get_nodes_in_group("enemies")[0]
	var defeated_id: String = enemy.get_meta("region_spawn_id")
	enemy.receive_hit(enemy.health.current)
	var xp: float = player.progression.snapshot().totalXp
	var gold: int = workshop.wallet_gold()
	var remaining: int = scene.remaining
	scene._on_enemy_defeated(enemy)
	verify(journey.defeated(defeated_id) and scene.remaining == remaining and player.progression.snapshot().totalXp == xp and workshop.wallet_gold() == gold,"duplicate defeat cannot grant rewards")
	verify(not scene._travel_region("c0"),"no remote region jump")
	var forward: Dictionary = layout.gates.filter(func(g):return g.toZone=="c0")[0]
	player.global_position = scene.region_view.position_for(forward)
	await physics_frame
	player.health.current = maxi(1,player.health.maximum/2)
	player.potions = 1
	var hp: int = player.health.current
	if not scene._travel_region("c0"):
		verify(scene._pending_region_gate == "c0","uncollected loot requires confirmation")
		verify(scene._travel_region("c0"),"confirmed physical passage")
	verify(scene.region_layout.zoneId == "c0" and scene.region_journey == journey,"same expedition in cave")
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	var back: Dictionary = scene.region_layout.gates.filter(func(g):return g.toZone=="f0")[0]
	verify(scene.region_view.cell_at(player.global_position) == Vector2i(back.x,back.y),"reciprocal cave gate arrival")
	verify(player.health.current == hp and player.potions == 1,"travel does not refill health or potions")
	verify(scene._travel_region("f0"),"travel back")
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	verify(scene.region_layout == layout and scene.remaining == remaining and not get_nodes_in_group("enemies").any(func(n):return n.get_meta("region_spawn_id","")==defeated_id),"return uses identical layout and defeated actor stays absent")
	verify(scene.inventory == inv and scene.workshop == workshop and scene.player == player,"character authorities unchanged")
	verify(journey.travel.snapshot().discovered == ["town","f0","c0"],"discovered zones recorded without duplicates")
	# All 35 map projections: instantiate at legal technical level and verify path field/gates.
	var all_count := 0
	for meta in Bridge.Catalog.list_regions():
		var sample := Bridge.Generator.generate(meta.zoneId,713,meta.minLevel,0)
		var view = View.new()
		if view.configure(sample):
			var start := Vector2i(sample.entrance.x,sample.entrance.y)
			var valid := true
			for point in sample.gates:
				valid = valid and view.distance_tiles(start,Vector2i(point.x,point.y)) >= 0
			if valid: all_count += 1
		view.free()
	verify(all_count == 35,"all 35 layouts supported by physical view pathfinder")
	player.global_position = scene.region_view.position_for(gate)
	await physics_frame
	verify(scene._travel_region("town") and scene.in_refuge and scene.region_journey == null and scene.refuge_map.visible,"return to refuge ends expedition")
	verify(player.progression.snapshot().totalXp >= xp and scene.inventory == inv,"XP/inventory retained")
	player.global_position = scene.RefugeView.LOCATIONS.world+Vector3(0,.1,0)
	verify(scene._start_region("f0",713),"new expedition starts")
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	player.health.damage(player.health.current)
	verify(scene._leave_regions_after_defeat() and scene.in_refuge and player.health.alive(),"defeat returns safely without reward replay")
	print("REGION_GAMEPLAY: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
