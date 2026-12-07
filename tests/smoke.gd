extends SceneTree

const Health = preload("res://scripts/health.gd")
const Combat = preload("res://scripts/combat.gd")
const Session = preload("res://scripts/session.gd")

var checks := 0
var failures := 0

func verify(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error("FAIL: " + message)
	else:
		print("PASS: " + message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var h = Health.new()
	h.setup(100)
	verify(h.damage(25) and h.current == 75, "damage")
	h.invulnerable = true
	verify(not h.damage(90) and h.current == 75, "invulnerability")
	h.invulnerable = false
	verify(h.heal(40) and h.current == 100, "heal clamp")
	verify(h.damage(500) and not h.alive() and not h.damage(1), "defeat once")
	h.free()
	verify(Combat.in_arc(Vector3.ZERO, Vector3.BACK, Vector3(0, 0, 2), 2.4, 65), "attack arc front")
	verify(not Combat.in_arc(Vector3.ZERO, Vector3.BACK, Vector3(0, 0, -2), 2.4, 65), "attack arc behind")
	verify(not Combat.in_arc(Vector3.ZERO, Vector3.BACK, Vector3(0, 0, 3), 2.4, 65), "attack range")
	var rewards = Session.new()
	verify(rewards.award(1, false) and not rewards.award(1, false) and rewards.gold == 10, "unique reward")
	verify(rewards.award(2, true) and rewards.gold == 85 and rewards.items.size() == 2, "boss reward")
	var scene = load("res://scenes/arena.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	await physics_frame
	var player = scene.player
	verify(scene.remaining == 3, "three initial enemies")
	verify(player.health.current == 100 and player.potion_cooldown == 0, "initial player")
	if ResourceLoader.exists("res://assets/models/warrior_reference.glb"):
		verify(player.visual.model != null and player.visual.animation_player != null, "real GLB loaded")
		for clip in ["idle", "walk", "run", "attack", "hit", "defeat"]:
			player.visual.play(clip, true)
			verify(player.visual.current_clip == clip, "GLB animation " + clip)
	else:
		verify(player.visual.fallback.visible, "fallback model")
	var start: Vector3 = player.global_position
	Input.action_press("move_right")
	for i in range(20):
		await physics_frame
	Input.action_release("move_right")
	verify(player.global_position.x > start.x + 0.25, "input moves player")
	var enemies := get_nodes_in_group("enemies")
	for e in enemies:
		e.set_physics_process(false)
	if ResourceLoader.exists("res://assets/models/esqueleto.gltf"):
		verify(enemies[0].visual.model != null, "real enemy GLTF loaded")
		for clip in ["idle", "walk", "attack", "hit", "defeat"]:
			enemies[0].visual.play(clip, true)
			verify(enemies[0].visual.current_clip == clip, "enemy GLTF animation " + clip)
	player.global_position = Vector3(3, 0.1, 1)
	player.velocity = Vector3.ZERO
	Input.action_press("move_right")
	for i in range(60):
		await physics_frame
	Input.action_release("move_right")
	verify(player.global_position.x < 4, "solid wall blocks movement")
	player.global_position = Vector3(0, 0.1, 6)
	player.velocity = Vector3.ZERO
	player.heading = Vector3(0, 0, -1)
	enemies[0].global_position = Vector3(0, 0.1, 4.5)
	await physics_frame
	await physics_frame
	Input.action_press("attack")
	await physics_frame
	Input.action_release("attack")
	for i in range(55):
		await physics_frame
	verify(enemies[0].health.current == 28, "input attack hits once")
	for i in range(40):
		await physics_frame
	var stamina_before: float = player.stamina
	Input.action_press("dodge")
	await physics_frame
	Input.action_release("dodge")
	await physics_frame
	verify(player.health.invulnerable and player.stamina < stamina_before, "input dodge consumes stamina and protects")
	for i in range(30):
		await physics_frame
	verify(not player.health.invulnerable, "dodge protection expires")
	player.global_position = Vector3(0, 0.1, 7)
	player.velocity = Vector3.ZERO
	# Direct controlled damage for reward checks, not a natural victory.
	for enemy in get_nodes_in_group("enemies"):
		enemy.receive_hit(1000)
	verify(scene.boss_spawned and scene.remaining == 1 and scene.session.gold == 30, "boss unlock and regular rewards")
	var boss = null
	for enemy in get_nodes_in_group("enemies"):
		if enemy.boss:
			boss = enemy
	verify(boss != null, "boss spawned")
	if boss != null:
		if ResourceLoader.exists("res://assets/models/rey_esqueleto.gltf"):
			verify(boss.visual.model != null and boss.visual.current_clip == "idle", "real boss GLTF and animation")
		boss.receive_hit(1000)
	verify(scene.remaining == 0 and scene.session.gold == 105 and scene.session.kills == 4, "reward and completion")
	player.receive_hit(40)
	verify(player.try_heal() and player.potion_cooldown == player.POTION_RECHARGE_SECONDS and player.health.current == 95, "potion")
	print("GODOT_SMOKE: ", checks - failures, "/", checks)
	quit(0 if failures == 0 else 1)
