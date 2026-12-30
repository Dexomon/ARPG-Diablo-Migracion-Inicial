extends "res://scripts/player.gd"
## Ambos héroes usan las reglas del entrenamiento. Solo el anfitrión los simula.
const Link = preload("res://scripts/coop/link.gd")
const HELP := 64
var axis := Vector2.ZERO
var aim := Vector3.FORWARD
var buttons := 0

static func command(move: Vector2, direction: Vector3, flags: int) -> PackedByteArray:
	var face := Vector2(direction.x,direction.z).normalized()
	return PackedByteArray([Link.INPUT,127+roundi(move.x*127),127+roundi(move.y*127),
		127+roundi(face.x*127),127+roundi(face.y*127),flags])

func sample(camera: Camera3D) -> PackedByteArray:
	var move := Input.get_vector("move_left","move_right","move_forward","move_backward")
	var direction := Vector3(move.x,0,move.y)
	if DisplayServer.get_name()!="headless":
		var point := aim_at_screen(camera,get_viewport().get_mouse_position(),64)
		if not point.is_empty(): direction=point.aim
	var flags := 0
	if Input.is_action_pressed("attack") or Input.is_action_pressed("attack_mouse"): flags|=1
	if Input.is_action_pressed("run"): flags|=2
	if Input.is_action_just_pressed("skill_1"): flags|=4
	if Input.is_action_just_pressed("skill_2"): flags|=8
	if Input.is_action_just_pressed("dodge"): flags|=16
	if Input.is_action_just_pressed("heal"): flags|=32
	if Input.is_action_pressed("interact"): flags|=HELP
	return command(move,direction,flags)

func take(data: PackedByteArray) -> void:
	axis=Vector2.ZERO
	buttons=0
	if data.size()!=6 or data[0]!=Link.INPUT or data[5]>=128: return
	axis=(Vector2(data[1]-127,data[2]-127)/127.0).limit_length()
	var facing := Vector3(data[3]-127,0,data[4]-127)
	if not facing.is_zero_approx(): aim=facing.normalized()
	buttons=data[5]

func movement_input() -> Vector2:
	return axis

func action_down(action: String) -> bool:
	return action=="run" and (buttons&2)!=0

func _pressed(action: String) -> bool:
	match action:
		"skill_1": return (buttons&4)!=0
		"skill_2": return (buttons&8)!=0
		"dodge": return (buttons&16)!=0
		"heal": return (buttons&32)!=0
	return false

func cursor_aim(_max_range: float = 10.0) -> Dictionary:
	return {"aim":aim,"targetId":0}

func _wants_basic_attack() -> bool:
	if (buttons&1)==0: return false
	heading=aim
	_attack_target_id=0
	_attack_has_point=true
	return true

func revive(hp: int) -> void:
	if health.alive(): return
	health.current=clampi(hp,1,health.maximum)
	health.invulnerable=false
	health.changed.emit(health.current,health.maximum)
	active=true
	velocity=Vector3.ZERO
	dodge_timer=0
	_dodge_until=-1
	aim=Vector3.FORWARD
	take(PackedByteArray())
	visual.play("idle",true)
	feedback.combat_text("En pie",Color("#8ef4cd"),2.2)
