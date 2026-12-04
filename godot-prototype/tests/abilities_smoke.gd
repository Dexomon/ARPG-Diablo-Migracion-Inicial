extends SceneTree
const Catalog = preload("res://scripts/abilities/catalog.gd")
const Controller = preload("res://scripts/abilities/controller.gd")
const Status = preload("res://scripts/abilities/status_effects.gd")
const Targeting = preload("res://scripts/abilities/targeting.gd")
var checks := 0
var failures := 0

func verify(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FAIL: " + message)
	else:
		print("PASS: " + message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	for cls in ["guerrero","cazador","arcanista","paladín","asesino","nigromante","monje"]:
		verify(not Catalog.for_class(cls).is_empty(), "skill catalog " + cls)
	var controller = Controller.new()
	var observed: Array[int] = []
	var accept := func(_skill: Dictionary, serial: int) -> bool:
		observed.append(serial)
		return true
	var reject := func(_skill: Dictionary, _serial: int) -> bool: return false
	verify(not controller.cast("hunter_shot", accept), "class rejection")
	verify(not controller.cast("warrior_cleave", reject) and controller.resource == 100, "rejected cast costs nothing")
	verify(controller.cast("warrior_cleave", accept) and controller.resource == 80 and observed == [1], "cast and resource")
	verify(not controller.cast("warrior_cleave", accept), "cooldown gate")
	controller.tick(3.0)
	verify(controller.resource == 100 and controller.remaining("warrior_cleave") == 0, "resource and cooldown recovery")
	controller.resource = 1
	verify(not controller.cast("warrior_cleave", accept), "resource gate")
	controller.resource = 100
	verify(controller.cast("warrior_cleave", accept) and observed == [1,2], "unique cast IDs")
	var status = Status.new()
	verify(status.add_guard(2) and status.mitigate_demo(11) == 6, "guard mitigation")
	status.tick(1)
	status.add_guard(0.5)
	verify(status.remaining("guard") == 1, "guard refresh not stacked")
	status.tick(1)
	verify(status.mitigate_demo(11) == 11, "guard expires")
	verify(not status.add_guard(-1), "invalid duration")
	var arena = load("res://scenes/arena.tscn").instantiate()
	root.add_child(arena)
	current_scene = arena
	for enemy in get_nodes_in_group("enemies"):
		enemy.set_physics_process(false)
	await physics_frame
	var player = arena.player
	var enemies := get_nodes_in_group("enemies")
	player.global_position = Vector3(0,0.1,6)
	player.heading = Vector3(0,0,-1)
	enemies[0].global_position = Vector3(0,0.1,4.2)
	enemies[1].global_position = Vector3(0,0.1,8.0)
	enemies[2].global_position = Vector3(8,0.1,6)
	await physics_frame
	await physics_frame
	Input.action_press("skill_1")
	await physics_frame
	Input.action_release("skill_1")
	await physics_frame
	verify(enemies[0].health.current == 20 and enemies[1].health.current == 56, "keyboard cleave only in arc")
	verify(player.abilities.resource < 81 and player.abilities.remaining("warrior_cleave") > 0, "arena resource and cooldown")
	for i in range(30):
		await physics_frame
	Input.action_press("skill_2")
	await physics_frame
	Input.action_release("skill_2")
	await physics_frame
	verify(player.effects.remaining("guard") > 0, "keyboard guard active")
	player.receive_hit(20)
	verify(player.health.current == 90, "guard integrated once")
	player.inventory_open = true
	verify(not player.try_skill("warrior_cleave"), "inventory blocks skill")
	player.inventory_open = false
	player.receive_hit(1000)
	verify(not player.try_skill("warrior_guard") and player.effects.remaining("guard") == 0, "defeat blocks skills clears effects")
	print("ABILITIES_SMOKE: ", checks-failures, "/", checks)
	quit(1 if failures else 0)
