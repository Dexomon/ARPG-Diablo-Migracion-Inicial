extends SceneTree
## Integration with the normal arena. Profile IO disabled, JSON only in RAM.
const Memory = preload("res://scripts/integration_c/encargo_field_memory.gd")
const Profile = preload("res://scripts/character/character_profile.gd")
var game
var errors := 0

func _initialize() -> void:
	_run.call_deferred()

func check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		push_error(message)

func _open() -> void:
	game = load("res://scenes/refuge_start.tscn").instantiate()
	game.checkpoints_enabled = false
	root.add_child(game)
	current_scene = game
	await physics_frame

func _close() -> void:
	game._close_panels()
	await process_frame
	await process_frame
	game.queue_free()
	await process_frame

func _ground() -> Array:
	return get_nodes_in_group("ground_pickups").filter(func(n): return n.get_parent()==game._zone and n.available())

func _gate(destination: String) -> bool:
	for g in game.region_layout.gates:
		if g.toZone!=destination: continue
		game.player.global_position = game.region_view.position_for(g)
		if game._travel_region(destination): return true
		return game._pending_region_gate==destination and game._travel_region(destination)
	return false

func _stone() -> bool:
	game.player.global_position = game.waypoint_node.global_position+Vector3.UP*.1
	return game._start_region("f0",-1,true)

func _run() -> void:
	await _open()
	game.player.global_position = game.RefugeView.LOCATIONS.world+Vector3.UP*.1
	if not game._start_region("f0",713):
		push_error("field unavailable")
		quit(1)
		return
	var journey = game.region_journey
	var layout: Dictionary = game.region_layout.duplicate(true)
	var issuer = game.reward_issuer
	var wings := []
	for mob in get_nodes_in_group("enemies"):
		mob.set_physics_process(false)
		if "/wing/" in str(mob.get_meta("region_spawn_id","")) and not mob.shield_enabled:
			wings.append(mob)
	if wings.size()<2:
		push_error("missing ordinary pair")
		quit(1)
		return
	var killed: String = wings[0].get_meta("region_spawn_id")
	var injured: String = wings[1].get_meta("region_spawn_id")
	wings[0].receive_hit(wings[0].health.current)
	wings[1].receive_hit(1)
	var hp: int = wings[1].health.current
	var position: Vector3 = wings[1].global_position
	var loot := _ground()
	check(loot.size()==1,"first kill drops once")
	var item: Dictionary = {} if loot.is_empty() else loot[0].payload.duplicate(true)
	var xp: float = game.player.progression.snapshot().totalXp
	var gold: int = game.workshop.wallet_gold()
	var fog: Dictionary = journey.exploration()
	var salt: int = game._trip_salt
	game.player.global_position = game.waypoint_node.global_position+Vector3.UP*.1
	check(game._interact() and "f0" in game.waypoint_zones,"activate stone")
	game._close_panels()
	check(game._begin_field_return(),"channel return")
	game._tick_field_return(3.1)
	if not game.in_refuge:
		push_error("failed to return")
		quit(1)
		return
	check(game.region_journey==null and journey.zone()=="town" and _ground().is_empty(),"park")
	check("f0" in game._waypoint_snapshot().discoveredZoneIds,"town discovery")
	game.next_difficulty = 1
	check(_stone(),"stone return")
	if game.region_journey==null:
		quit(1)
		return
	check(game.region_journey==journey and game.region_layout==layout and game.difficulty==layout.difficultyIndex,"retained layout")
	check(game.reward_issuer==issuer and salt==game._trip_salt,"session identities")
	check(journey.exploration().has_all(fog.keys()) and game._near_waypoint(),"old fog plus stone")
	check(game.workshop.wallet_gold()==gold and game.player.progression.snapshot().totalXp==xp,"no new rewards")
	var found := false
	for mob in get_nodes_in_group("enemies"):
		if mob.get_parent()!=game._zone: continue
		var id: String = mob.get_meta("region_spawn_id","")
		check(id!=killed,"no resurrection")
		if id==injured:
			found = mob.health.current==hp and mob.global_position.is_equal_approx(position)
	check(found,"injury and position")
	loot = _ground()
	check(loot.size()==1 and loot[0].payload==item,"same ground item")
	if not loot.is_empty():
		game.player.global_position = loot[0].global_position
		check(loot[0].interact(game.inventory,game.player.global_position),"collect")
	check(_gate("c0") and _gate("f0") and _gate("town"),"cross region and return by gate")
	check(_stone() and _ground().is_empty(),"no ground replay")
	game.player.health.damage(game.player.health.current)
	check(game._leave_regions_after_defeat() and _stone() and journey.defeated(killed),"defeat preserves map")
	var profile := Profile.capture(game.player.progression,game.inventory,game.workshop,game.next_difficulty,
		game.paragon,game.passive_authority,game.player.skill_authority,game.campaign,game.display_name,
		game.character_id,game.waypoint_zones,game.player.appearance)
	Memory.journal_only(profile)
	var restored := Profile.reconstruct(JSON.parse_string(JSON.stringify(profile,"",false,true)),game.loot_bridge,
		game.equipment_stats,"qa:restore",game.selected_class,game.character_id)
	check(restored.get("waypointZones",[])==["f0"] and not profile.has("exploration"),"only transit in map save")
	var journal := {"campaign":{"eliteBindings":[{"receiptId":""},{"receiptId":"proof"}]}}
	Memory.journal_only(journal)
	check(journal.campaign.eliteBindings==[{"receiptId":"proof"}],"pending reservations never pin next session")
	await _close()
	await _open()
	check(game._world_session==null,"new arena has no old maps")
	game.waypoint_zones = restored.get("waypointZones",[])
	game.player.global_position = game.waypoint_node.global_position+Vector3.UP*.1
	check(game._start_region("f0",714,true),"restored stone")
	if game.region_journey!=null:
		check(game.region_layout.seed==714 and game.region_layout!=layout,"fresh map")
		check(not game.region_journey.defeated(killed) and "c0" not in game.region_journey.visited(),"fresh ledgers")
	await _close()
	print("Normal world session failures: ",errors)
	quit(1 if errors else 0)
