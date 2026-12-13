extends "res://scripts/enemy.gd"
## One shared alarm per pack. An approach has a short commitment window.
## Never hold a windup, reset a cooldown or displace a restored actor.
signal contact(actor: Node3D)
var squad: Dictionary
var wait_seconds := 0.0
var wing := 0.0
var patrol := Vector3.ZERO
var _outbound := true
var _rest := 0.0
var _origin := Vector3.ZERO
var _released := false
var _approach_time := 0.0

func _ready() -> void:
	super._ready()
	_origin = global_position

func _physics_process(delta: float) -> void:
	if squad.get("awake", false):
		if _released:
			_approach_time += delta
		else:
			wait_seconds = maxf(0.0, wait_seconds - delta)
	super._physics_process(delta)

func _idle_motion(delta: float) -> Vector3:
	if squad.awake or patrol.length_squared() <= 0.5 or skill_stun > 0:
		return Vector3.ZERO
	_rest = maxf(0.0, _rest - delta)
	if _rest > 0:
		return Vector3.ZERO
	var destination := _origin + patrol if _outbound else _origin
	var diff := destination - global_position
	diff.y = 0
	if diff.length_squared() < 0.05 or test_move(global_transform, diff.limit_length(0.35)):
		_outbound = not _outbound
		_rest = 1.35
		return Vector3.ZERO
	heading = diff.normalized()
	return heading * effective_move_speed() * 0.45

func regional_pursuit(distance: float) -> bool:
	if squad.is_empty() or _released:
		return super.regional_pursuit(distance)
	if not squad.awake and distance <= REGION_ACQUIRE_DISTANCE:
		contact.emit(self)
		_released = true
	if not squad.awake:
		return false
	# Reserves answer a breach early. The existing retention radius still
	# rejects remote pulls, even after the pack has been alerted.
	if distance <= 7.0 or wait_seconds <= 0.0 or squad.losses >= 2:
		_released = true
	if not _released:
		return false
	if distance <= REGION_RETAIN_DISTANCE:
		super.alert_region(target.global_position)
	return super.regional_pursuit(distance)

func alert_region(observer: Vector3) -> bool:
	if not super.alert_region(observer):
		return false
	_released = true
	return true

func _open_approach(offset: Vector3) -> Vector3:
	if wing == 0.0 or _approach_time >= 3.2:
		return offset
	var influence := clampf((offset.length() - reach - 0.8) / 5.0, 0.0, 1.0)
	var angle := wing * influence * minf(1.0, 3.2 - _approach_time)
	if absf(angle) < 0.01:
		return offset
	var direction := offset.rotated(Vector3.UP, angle)
	# Don't commit to an arc into a wall. Occluded pursuit uses shared BFS.
	if test_move(global_transform, direction.normalized() * 1.1):
		return offset
	return direction
