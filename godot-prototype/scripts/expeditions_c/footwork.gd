extends RefCounted
## Local decisions only for expedition pack members. No proximity scans,
## navigation changes or RNG. Caller keeps authority over attacks and speed.
var _bypass := Vector3.ZERO
var _commit := 0.0
var _retry := 0.0
var _step := Vector3.ZERO
var _step_left := 0.0
var _side := 1.0

func setup(id: String, wing: float) -> void:
	_side = signf(wing) if wing != 0.0 else (1.0 if posmod(id.hash(), 2) == 0 else -1.0)

func tick(delta: float) -> void:
	_commit = maxf(0.0, _commit-delta)
	_retry = maxf(0.0, _retry-delta)
	_step_left = maxf(0.0, _step_left-delta)

func _blocked_by_peer(body: CharacterBody3D, forward: Vector3) -> bool:
	for i in body.get_slide_collision_count():
		var collision := body.get_slide_collision(i)
		var peer := collision.get_collider() as CharacterBody3D
		if peer != null and peer.is_in_group("enemies") and collision.get_normal().dot(forward) < -.47:
			return true
	return false

func approach(body: CharacterBody3D, direct: Vector3, approach_path: Vector3) -> Vector3:
	var forward := direct.normalized()
	if _commit > 0.0 and _bypass.dot(forward) > .12:
		return _bypass
	if _retry > 0.0 or not _blocked_by_peer(body,forward):
		return approach_path
	_retry = .49
	# Probe both shoulders once, then commit briefly to avoid left/right jitter.
	for side in [_side, -_side]:
		var candidate := forward.rotated(Vector3.UP, 1.24*float(side))
		if not body.test_move(body.global_transform, candidate*.79):
			_bypass = candidate
			_commit = .34
			return candidate
	return approach_path

func after_shot(body: CharacterBody3D, offset: Vector3, speed: float, hit: bool) -> void:
	_step_left = 0
	_commit = 0
	var forward := offset.normalized()
	if forward.is_zero_approx() or speed <= 0:
		return
	# A miss changes the preferred flank. At close range, also create space.
	if not hit:
		_side *= -1.0
	var back := .62 if offset.length_squared() < 12.25 else .08
	for side in [_side, -_side]:
		var direction := (forward.cross(Vector3.UP)*float(side)-forward*back).normalized()
		var duration := .34
		var velocity := direction * minf(speed*.62, 2.5)
		if not body.test_move(body.global_transform, velocity*duration):
			_step = velocity
			_step_left = duration
			return

func recovery() -> Vector3:
	return _step if _step_left > 0 else Vector3.ZERO
