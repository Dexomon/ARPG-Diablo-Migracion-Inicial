extends SceneTree
const Item = preload("res://scripts/items/item.gd")
var checks = 0
var failures = 0
var impacts: Array[int] = []
func verify(ok: bool, text: String) -> void:
	checks += 1
	if ok: print("PASS: "+text)
	else:
		failures += 1
		push_error("FAIL: "+text)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.checkpoints_enabled = false
	root.add_child(arena)
	current_scene = arena
	await physics_frame
	var player = arena.player
	var enemies := get_nodes_in_group("enemies")
	for enemy in enemies: enemy.set_physics_process(false)
	player.global_position = Vector3(0,0.1,6)
	player.heading = Vector3(0,0,-1)
	var enemy = enemies[0]
	enemy.global_position = Vector3(0,0.1,4.5)
	# Keep a real enemy alive long enough for two hits in both modes.
	enemy.health.setup(10000)
	player.strike.connect(func(n): impacts.append(n))
	await physics_frame
	await physics_frame
	var hp: int = enemy.health.current
	Input.action_press("attack")
	await physics_frame
	Input.action_release("attack")
	await physics_frame
	var committed: float = player.attack_timer
	verify(committed > 0 and not player.did_hit,"attack started before incoming damage")
	var did: bool = player.did_hit
	var clip: String = player.visual.current_clip
	var before: int = player.health.current
	# Use a deterministic seed for real combat; select an applied incoming hit.
	for i in range(8):
		if player.receive_hit(1): break
	verify(player.health.current < before and player.health.alive(),"nonlethal damage applied")
	verify(player.attack_timer == committed and player.did_hit == did and player.visual.current_clip == clip,"incoming damage preserves committed swing and clip")
	# Menu open while swing is winding up must freeze all simulation.
	arena.inventory_panel.toggle()
	verify(paused and player.inventory_open and not player.can_process() and not enemy.can_process(),"inventory pauses both actors")
	var old_hp: int = player.health.current
	var old_pos: Vector3 = player.global_position
	var old_cooldown: float = player.cooldown
	var old_resource: float = player.abilities.resource
	var old_enemy_hp: int = enemy.health.current
	enemy.state = enemy.State.WINDUP
	enemy.timer = 0.4
	enemy.set_physics_process(true)
	Input.action_press("move_left")
	for i in range(30): await physics_frame
	Input.action_release("move_left")
	verify(player.global_position == old_pos and player.health.current == old_hp and enemy.health.current == old_enemy_hp and player.cooldown == old_cooldown and player.abilities.resource == old_resource and player.attack_timer == committed,"movement, health, cooldown and pending strike frozen")
	verify(enemy.timer == 0.4,"enemy windup timer frozen")
	enemy.set_physics_process(false)
	verify(arena.inventory_panel.can_process() and arena.hud._pause.visible,"UI remains live during pause")
	verify(arena.inventory_panel._bag_grid.get_child_count() == arena.inventory.capacity,"all inventory slots visible")
	verify(arena.inventory_panel._gear_grid.get_child_count() == 7,"all equipment slots visible including empty")
	if arena.calibrated:
		arena._toggle_menu(arena.workshop_panel)
		verify(paused and not arena.inventory_panel.panel.visible and arena.workshop_panel.panel.visible,"switching panels keeps pause and exclusivity")
		arena._toggle_menu(arena.cube_panel)
		verify(paused and not arena.workshop_panel.panel.visible and arena.cube_panel.panel.visible,"Cubo keeps pause")
		arena._toggle_menu(arena.paragon_panel)
		verify(paused and arena.paragon_panel.panel.visible and not arena.cube_panel.panel.visible,"Paragon keeps pause")
		arena._toggle_menu(arena.class_panel)
		verify(paused and arena.class_panel.panel.visible and not arena.paragon_panel.panel.visible,"class selector keeps pause")
		arena._toggle_menu(arena.dungeon_panel)
		verify(paused and arena.dungeon_panel.panel.visible and not arena.class_panel.panel.visible,"expedition selector keeps pause")
	Input.action_press("close_menu")
	await process_frame
	await process_frame
	Input.action_release("close_menu")
	verify(not paused and not player.inventory_open and not arena.hud._pause.visible,"Escape closes and resumes")
	for i in range(ceili(player._attack_duration()*60)+4):
		if not impacts.is_empty(): break
		await physics_frame
	verify(enemy.health.current < hp and impacts == [1],"interrupted-by-menu swing resolves exactly once on resume")
	verify(enemy.feedback.get_children().any(func(n): return n is Label3D and n.text.is_valid_int()),"actual damage number spawned")
	# Complete the recovery; the committed strike may never resolve twice.
	for i in range(ceili(player._attack_duration()*60)+4): await physics_frame
	verify(impacts == [1],"single impact after recovery")
	# A miss must not be reported as damage.
	for other in enemies: other.global_position = Vector3(-11,0.1,-11)
	await physics_frame
	Input.action_press("attack")
	await physics_frame
	Input.action_release("attack")
	for i in range(ceili(player._attack_duration()*60)+4): await physics_frame
	verify(impacts == [1,0],"out-of-range attack reports a miss")
	verify(not arena.hud._details.visible,"technical stats hidden by default")
	arena.hud.toggle_details()
	verify(arena.hud._details.visible,"details available on demand")
	arena.hud.toggle_details()
	arena.inventory_panel.toggle()
	await process_frame
	verify(arena.inventory_panel.panel.get_global_rect().size.x <= root.get_visible_rect().size.x and arena.inventory_panel.panel.get_global_rect().size.y <= root.get_visible_rect().size.y,"inventory fits viewport")
	if not arena.calibrated:
		var helmet := Item.make("ui-test-casco","casco")
		verify(arena.inventory.add(helmet),"demo item added while paused")
		arena.inventory_panel._bag_grid.get_child(0).pressed.emit()
		verify(arena.inventory_panel._detail.text.contains("Casco") and not arena.inventory_panel._equip_button.disabled,"grid selection displays item detail")
		arena.inventory_panel._equip_button.pressed.emit()
		verify(arena.inventory.equipment().has("casco") and arena.inventory.bag().is_empty(),"equip button transfers exact item via inventory authority")
		arena.inventory_panel._gear_grid.get_child(1).pressed.emit()
		arena.inventory_panel._remove_button.pressed.emit()
		verify(not arena.inventory.equipment().has("casco") and arena.inventory.owns(helmet.id),"unequip retains exact ownership")
	arena.inventory_panel.toggle()
	verify(not paused,"same menu toggles closed")
	# Death, unlike normal hit, cancels pending attack.
	player.attack_timer = 0.5
	player.did_hit = false
	player.health.damage(player.health.current)
	verify(not player.active and player.attack_timer == 0.0 and player.did_hit,"death cancels pending swing")
	print("COMBAT_UI: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
