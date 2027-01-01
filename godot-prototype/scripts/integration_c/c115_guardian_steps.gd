extends RefCounted
## Steering only. Enemy owns timing, attack geometry, speed and collision response.
# Approach angle (radians), distance over which it closes, sidestep seconds,
# backward fraction relative to lateral movement after the strike.
const STEPS := {
	"forest-rey-esqueleto": [0.24, 3.5, 0.30, 0.0],
	"ash-matriarca-arana": [0.78, 3.0, 0.55, 0.1],
	"frost-coloso-magma": [0.0, 4.0, 0.0, 0.0],
	"citadel-senor-vacio": [0.42, 4.0, 0.42, 0.85],
	"abyss-dragon-ancestral": [0.56, 6.0, 0.36, 0.35],
	"wandering": [0.38, 3.0, 0.25, 0.25]
}
const PATROL := 1.8
var _profile: Array
var _wandering := false
var _initial := 1.0
var _side := 1.0
var _avoid := 0.0
var _step := Vector3.ZERO
var _window := 0.0
var _target := 0
var _home := Vector3.ZERO
var _end := Vector3.ZERO
var _outbound := false
var _on_route := false
var _wait := 0.0

func configure(spawn: String, creature: Dictionary, guardian: bool) -> bool:
	if spawn.is_empty() or spawn.begins_with("summon/") or spawn.begins_with("pack-v2/"):
		return false
	_wandering = creature.get("wanderingBoss",false) and not guardian
	var key := str(creature.get("creatureId",""))
	if not _wandering and (not guardian or key=="wandering" or not STEPS.has(key)):
		return false
	_profile = STEPS["wandering" if _wandering else key]
	_initial = -1.0 if (spawn.hash() & 1)==0 else 1.0
	reset()
	return true

func reset() -> void:
	_side = _initial
	_avoid = 0.0
	_step = Vector3.ZERO
	_window = 0.0
	_target = 0
	_on_route = false
	_wait = 0.0

func engage(id: int, delta: float) -> void:
	if id!=_target:
		reset()
		_target = id
	_avoid = maxf(0.0,_avoid-delta)

func approach(body: CharacterBody3D, offset: Vector3, reach: float) -> Vector3:
	var forward := Vector3(offset.x,0,offset.z)
	var gap := forward.length()-reach
	if body.get_slide_collision_count()>0: _avoid = .5
	if gap<=.35 or _avoid>0.0: return forward.normalized()
	var weight := smoothstep(.35,float(_profile[1]),gap)
	return forward.normalized().rotated(Vector3.UP,_side*float(_profile[0])*weight)

func after_strike(body: CharacterBody3D, facing: Vector3, speed: float, hit: bool) -> void:
	_step = Vector3.ZERO
	_window = float(_profile[2])
	if _window<=0 or _target==0: return
	var forward := Vector3(facing.x,0,facing.z).normalized()
	if forward.is_zero_approx(): return
	if not hit: _side = -_side
	for flank: float in [_side,-_side]:
		var dir := Vector3.UP.cross(forward)*flank-forward*float(_profile[3])
		var candidate := dir.normalized()*speed*.70
		if not body.test_move(body.global_transform,candidate*_window):
			_step = candidate
			_side = -flank
			return

func recovery(body: CharacterBody3D, remaining: float, delta: float) -> Vector3:
	if remaining<=0 or remaining>_window or _step.is_zero_approx() or delta<=0:
		return Vector3.ZERO
	var motion := _step*minf(remaining,delta)
	if body.test_move(body.global_transform,motion):
		_step = Vector3.ZERO
		return Vector3.ZERO
	return motion/delta

# A single reversible segment for the existing event. Use the actual position
# after restoration or disengagement. Never displace an actor through a wall.
func idle(body: CharacterBody3D, delta: float, speed: float) -> Vector3:
	if _target!=0: reset()
	if not _wandering or delta<=0: return Vector3.ZERO
	_wait = maxf(0.0,_wait-delta)
	if _wait>0: return Vector3.ZERO
	if not _on_route:
		_home = body.global_position
		for axis: Vector3 in [Vector3.RIGHT*_side,Vector3.LEFT*_side,Vector3.FORWARD*_side,Vector3.BACK*_side]:
			if not body.test_move(body.global_transform,axis*PATROL):
				_end = _home+axis*PATROL
				_outbound = true
				_on_route = true
				break
		if not _on_route:
			_wait = 1.5
			return Vector3.ZERO
	var gap := (_end if _outbound else _home)-body.global_position
	gap.y = 0.0
	if gap.length_squared()<.0004:
		if not _outbound:
			_on_route = false
			_side = -_side
		_outbound = false
		_wait = 1.25
		return Vector3.ZERO
	var motion := gap.limit_length(minf(1.0,speed)*delta)
	if body.test_move(body.global_transform,motion):
		_outbound = false
		_wait = .5
		return Vector3.ZERO
	return motion/delta
