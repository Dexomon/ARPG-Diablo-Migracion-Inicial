extends CharacterBody3D

signal defeated(enemy)
const Health = preload("res://scripts/health.gd")
const Combat = preload("res://scripts/combat.gd")
const Visual = preload("res://scripts/visual.gd")
const Feedback = preload("res://scripts/abilities/feedback.gd")
var feedback = Feedback.new()

enum State { IDLE, CHASE, WINDUP, RECOVERY, DEAD }
var health = Health.new()
var visual = Visual.new()
var target: CharacterBody3D
var boss: bool = false
var encounter_profile: Dictionary = {}
var state: State = State.IDLE
var timer: float = 0.0
var heading := Vector3.FORWARD
var telegraph: MeshInstance3D
var damage_amount: int = 12
var reach: float = 1.7
var move_speed: float = 2.4
var path_provider: Callable

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1 | 2 | 4
	add_to_group("enemies")
	add_child(health)
	health.setup(roundi(encounter_profile.health) if not encounter_profile.is_empty() else (220 if boss else 56))
	health.defeated.connect(_defeat)
	if boss:
		damage_amount = 25
		reach = 2.8
		move_speed = 1.8
	if not encounter_profile.is_empty(): damage_amount = maxi(1,roundi(encounter_profile.damage))
	var h := 2.5 if boss else 1.6
	var r := 0.65 if boss else 0.35
	var collider := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = r
	capsule.height = h
	collider.shape = capsule
	collider.position.y = h * 0.5
	add_child(collider)
	add_child(visual)
	add_child(feedback)
	visual.setup("res://assets/models/rey_esqueleto.gltf" if boss else "res://assets/models/esqueleto.gltf", Color("#ad6552") if boss else Color("#c6c0a0"), r, h, true)
	telegraph = MeshInstance3D.new()
	var disk := CylinderMesh.new()
	disk.top_radius = reach
	disk.bottom_radius = reach
	disk.height = 0.025
	telegraph.mesh = disk
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.9, 0.18, 0.10, 0.32)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	telegraph.material_override = mat
	telegraph.position.y = 0.02
	add_child(telegraph)
	telegraph.hide()

func receive_hit(amount: int) -> bool:
	var before: int = health.current
	if not health.damage(amount): return false
	feedback.damage_number(before - health.current, Color("#f0cd8a"), 3.0 if boss else 2.0)
	return true

func _defeat() -> void:
	state = State.DEAD
	velocity = Vector3.ZERO
	telegraph.hide()
	visual.play("defeat", true)
	collision_layer = 0
	collision_mask = 0
	defeated.emit(self)
	get_tree().create_timer(1.5, false).timeout.connect(queue_free)

func _physics_process(delta: float) -> void:
	if state == State.DEAD or not is_instance_valid(target) or not target.health.alive():
		return
	var offset: Vector3 = target.global_position - global_position
	offset.y = 0
	var distance := offset.length()
	var desired := Vector3.ZERO
	match state:
		State.IDLE, State.CHASE:
			if distance > 13:
				state = State.IDLE
				visual.play("idle")
			elif distance <= reach and Combat.clear_path(self, target):
				state = State.WINDUP
				timer = 1.05 if boss else 0.70
				heading = offset.normalized() if distance > 0.001 else heading
				telegraph.show()
				visual.play("attack", true)
			else:
				state = State.CHASE
				var pursuit := offset
				if path_provider.is_valid() and not Combat.clear_path(self,target):
					pursuit = path_provider.call(global_position,target.global_position)-global_position
					pursuit.y = 0
				if pursuit.length_squared() > .0001: heading = pursuit.normalized()
				desired = pursuit.normalized() * move_speed
				visual.play("walk")
		State.WINDUP:
			timer -= delta
			if timer <= 0:
				telegraph.hide()
				# Circular preview matches circular damage; line of sight still required.
				if distance <= reach and Combat.clear_path(self, target):
					target.receive_hit(damage_amount)
				state = State.RECOVERY
				timer = 1.20 if boss else 0.55
		State.RECOVERY:
			timer -= delta
			if timer <= 0:
				state = State.CHASE
				visual.play("idle")
	visual.rotation.y = lerp_angle(visual.rotation.y, atan2(heading.x, heading.z), minf(1, delta * 12))
	velocity.x = desired.x
	velocity.z = desired.z
	velocity.y = -2.0 if is_on_floor() else velocity.y - 9.8 * delta
	move_and_slide()
