extends Node3D

const Inputs = preload("res://scripts/input_actions.gd")
const Player = preload("res://scripts/player.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Session = preload("res://scripts/session.gd")
const Hud = preload("res://scripts/hud.gd")

const Inventory = preload("res://scripts/items/inventory.gd")
const Rewards = preload("res://scripts/items/rewards.gd")
const Pickup = preload("res://scripts/items/pickup.gd")
const Chest = preload("res://scripts/items/chest.gd")
const InventoryPanel = preload("res://scripts/items/inventory_panel.gd")

const Journal = preload("res://scripts/quests/journal.gd")
const TrainingNPC = preload("res://scripts/quests/npc.gd")
var journal = Journal.new()
var player
var inventory = Inventory.new()
var inventory_panel = InventoryPanel.new()
var session = Session.new()
var hud = Hud.new()
var remaining: int = 0
var boss_spawned: bool = false
var camera: Camera3D
# Fixed training rewards, not the encounter XP formula of Balance 2.0.
const TRAINING_XP_NORMAL := 600
const TRAINING_XP_BOSS := 1200

func _ready() -> void:
	Inputs.configure()
	journal.start("arena_training")
	_make_box(Vector3(0, -0.25, 0), Vector3(28, 0.5, 28), Color("#4b5349"))
	for position in [Vector3(-14, 1, 0), Vector3(14, 1, 0)]:
		_make_box(position, Vector3(0.5, 2, 28), Color("#4a4844"))
	for position in [Vector3(0, 1, -14), Vector3(0, 1, 14)]:
		_make_box(position, Vector3(28, 2, 0.5), Color("#4a4844"))
	_make_box(Vector3(5, 0.75, 1), Vector3(2, 1.5, 3), Color("#77706a"))
	_make_box(Vector3(-5, 1, -4), Vector3(3, 2, 1), Color("#77706a"))
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-55, -35, 0)
	light.light_energy = 1.4
	light.shadow_enabled = true
	add_child(light)
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#171f26")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#bcc9db")
	env.ambient_light_energy = 0.55
	world.environment = env
	add_child(world)
	player = Player.new()
	player.position = Vector3(0, 0.1, 4)
	add_child(player)
	inventory.character_class = player.CHARACTER_CLASS
	inventory.level = player.progression.snapshot().level
	player.progression.changed.connect(_on_progression_changed)
	camera = Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 13
	camera.rotation_degrees.x = -50
	add_child(camera)
	camera.current = true
	_update_camera(1.0)
	add_child(hud)
	inventory_panel.inventory = inventory
	add_child(inventory_panel)
	var chest = Chest.new()
	chest.position = Vector3(-3, 0, 6)
	add_child(chest)
	var npc = TrainingNPC.new()
	npc.journal = journal
	npc.position = Vector3(4, 0, 8)
	add_child(npc)
	for p in [Vector3(-3, 0.1, -4), Vector3(0, 0.1, -6), Vector3(3, 0.1, -4)]:
		_spawn(p, false)
	hud.refresh(player, session, remaining)
	hud.set_quest(journal.description("arena_training"))

func _make_box(pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.position = pos
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material_override = material
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collider.shape = shape
	body.add_child(mesh)
	body.add_child(collider)
	add_child(body)

func _spawn(pos: Vector3, boss: bool) -> void:
	var enemy := Enemy.new()
	enemy.boss = boss
	enemy.target = player
	enemy.position = pos
	enemy.defeated.connect(_on_enemy_defeated)
	add_child(enemy)
	remaining += 1

func _on_enemy_defeated(enemy) -> void:
	if not session.award(enemy.get_instance_id(), enemy.boss):
		return
	remaining -= 1
	var event_id := "defeat:%d" % enemy.get_instance_id()
	if player.progression.grant(event_id, TRAINING_XP_BOSS if enemy.boss else TRAINING_XP_NORMAL).is_empty():
		push_error("Training XP receipt rejected: " + event_id)
	journal.record(event_id, "enemy_defeated", "skeleton_king" if enemy.boss else "skeleton")
	var pickup = Pickup.new()
	pickup.payload = Rewards.enemy_drop(enemy.get_instance_id(), enemy.boss)
	pickup.position = enemy.global_position
	add_child(pickup)
	if remaining == 0 and not boss_spawned and player.health.alive():
		boss_spawned = true
		_spawn(Vector3(0, 0.1, -9), true)

func _on_progression_changed(result: Dictionary) -> void:
	inventory.level = result.state.level

func _update_camera(delta: float) -> void:
	var desired: Vector3 = player.global_position + Vector3(0, 10, 8.39)
	camera.global_position = camera.global_position.lerp(desired, minf(delta * 7, 1))

func _interact() -> bool:
	if not player.health.alive():
		return false
	var nearest: Node3D = null
	var distance := 2.0
	for target in get_tree().get_nodes_in_group("interactables"):
		if not target.available():
			continue
		var d: float = target.global_position.distance_to(player.global_position)
		if d <= distance:
			distance = d
			nearest = target
	return nearest.interact(inventory, player.global_position) if nearest != null else false

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("restart"):
		get_tree().reload_current_scene()
		return
	if Input.is_action_just_pressed("inventory"):
		player.inventory_open = inventory_panel.toggle()
	if Input.is_action_just_pressed("interact"):
		_interact()
	_update_camera(delta)
	hud.refresh(player, session, remaining)
	hud.set_quest(journal.description("arena_training"))
