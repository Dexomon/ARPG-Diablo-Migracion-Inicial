extends CharacterBody3D

signal strike(count: int)
signal changed
const Health = preload("res://scripts/health.gd")
const Combat = preload("res://scripts/combat.gd")
const Visual = preload("res://scripts/visual.gd")

const Abilities = preload("res://scripts/abilities/controller.gd")
const Status = preload("res://scripts/abilities/status_effects.gd")
const Targeting = preload("res://scripts/abilities/targeting.gd")
const Feedback = preload("res://scripts/abilities/feedback.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const Stats = preload("res://scripts/progression/stats.gd")
var progression = Progression.new()
var stat_preview: Dictionary = {}
var _stats = Stats.new()
const CHARACTER_CLASS := "guerrero"
var abilities = Abilities.new()
var effects = Status.new()
var feedback = Feedback.new()
var skill_timer: float = 0.0
var health = Health.new()
var visual = Visual.new()
var heading := Vector3(0, 0, 1)
var stamina: float = 100.0
var potions: int = 3
var attack_timer: float = 0.0
var cooldown: float = 0.0
var dodge_timer: float = 0.0
var did_hit: bool = false
var hit_pause: float = 0.0
var active: bool = true
var inventory_open: bool = false

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1 | 4
	add_to_group("player")
	add_child(health)
	health.setup(100)
	health.defeated.connect(_defeat)
	progression.changed.connect(_on_progression_changed)
	_refresh_stats()
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	shape.shape = capsule
	shape.position.y = 0.9
	add_child(shape)
	add_child(visual)
	add_child(feedback)
	visual.setup("res://assets/models/warrior_reference.glb", Color("#c29961"), 0.38, 1.8)

func _refresh_stats() -> void:
	stat_preview = _stats.evaluate(CHARACTER_CLASS, progression.snapshot())

func _on_progression_changed(_result: Dictionary) -> void:
	_refresh_stats()
	changed.emit()

func receive_hit(amount: int) -> bool:
	if not health.damage(effects.mitigate_demo(amount)):
		return false
	if health.alive():
		hit_pause = 0.16
		attack_timer = 0.0
		skill_timer = 0.0
		did_hit = true
		visual.play("hit", true)
	changed.emit()
	return true

func _defeat() -> void:
	active = false
	effects.clear()
	velocity = Vector3.ZERO
	visual.play("defeat", true)

func try_heal() -> bool:
	if not active or potions <= 0 or not health.heal(35):
		return false
	potions -= 1
	changed.emit()
	return true

func _execute_skill(skill: Dictionary, _cast_id: int) -> bool:
	if skill.shape == "self":
		if not effects.add_guard():
			return false
		feedback.flash(Color("#79b4ef"), 0.9)
	else:
		strike.emit(Targeting.resolve(self, heading, get_tree().get_nodes_in_group("enemies"), skill))
		feedback.flash(Color("#e6b96a"), skill.reach)
		visual.play("attack", true)
	skill_timer = 0.35
	return true

func try_skill(id: String) -> bool:
	if not active or inventory_open or attack_timer > 0 or dodge_timer > 0 or hit_pause > 0 or skill_timer > 0:
		return false
	return abilities.cast(id, _execute_skill)

func _physics_process(delta: float) -> void:
	if not active:
		return
	abilities.tick(delta)
	effects.tick(delta)
	skill_timer = maxf(0, skill_timer - delta)
	cooldown = maxf(0, cooldown - delta)
	hit_pause = maxf(0, hit_pause - delta)
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
	var direction := Vector3(input.x, 0, input.y)
	if Input.is_action_just_pressed("heal"):
		try_heal()
	if dodge_timer <= 0 and attack_timer <= 0 and hit_pause <= 0 and skill_timer <= 0:
		if direction.length_squared() > 0.001:
			heading = direction.normalized()
		if Input.is_action_just_pressed("skill_1") and try_skill("warrior_cleave"):
			pass
		elif Input.is_action_just_pressed("skill_2") and try_skill("warrior_guard"):
			pass
		elif Input.is_action_just_pressed("dodge") and stamina >= 25:
			stamina -= 25
			dodge_timer = 0.28
			health.invulnerable = true
		elif not inventory_open and (Input.is_action_just_pressed("attack") or Input.is_action_just_pressed("attack_mouse")) and cooldown <= 0:
			attack_timer = 1.2
			cooldown = 1.2
			did_hit = false
			visual.play("attack", true)
	visual.rotation.y = lerp_angle(visual.rotation.y, atan2(heading.x, heading.z), minf(delta * 15, 1))
	var desired := Vector3.ZERO
	if dodge_timer > 0:
		dodge_timer = maxf(0, dodge_timer - delta)
		desired = heading * 11.0
		visual.play("run")
		if dodge_timer == 0:
			health.invulnerable = false
	elif attack_timer > 0:
		attack_timer = maxf(0, attack_timer - delta)
		if not did_hit and attack_timer <= 0.65:
			did_hit = true
			strike.emit(Combat.hit_targets(self, heading, get_tree().get_nodes_in_group("enemies"), 2.4, 28))
	elif hit_pause <= 0 and skill_timer <= 0:
		var running := Input.is_action_pressed("run") and stamina > 0 and direction.length_squared() > 0.001
		desired = direction * (7.0 if running else 4.0)
		stamina = maxf(0, stamina - 14 * delta) if running else minf(100, stamina + 18 * delta)
		visual.play("idle" if desired.length_squared() < 0.001 else ("run" if running else "walk"))
	velocity.x = move_toward(velocity.x, desired.x, 35 * delta)
	velocity.z = move_toward(velocity.z, desired.z, 35 * delta)
	velocity.y = -2.0 if is_on_floor() else velocity.y - 9.8 * delta
	move_and_slide()
	if global_position.y < -5:
		global_position = Vector3(0, 0.2, 0)
		velocity = Vector3.ZERO
	changed.emit()
