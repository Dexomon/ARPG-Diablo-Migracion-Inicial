extends RefCounted
## Host/local movement only. No node lookup, group scans, timers for attacks or RNG.
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology_data.gd")
const Behaviour = preload("res://scripts/encounter_ecology_v2/behavior_profiles/behavior_data.gd")
const Footwork = preload("res://scripts/expeditions_c/footwork.gd")
const Packs = preload("res://scripts/integration/region_pack_activation.gd")
# Outer angle (radians), metres to open the curve, minimum lane fraction.
const SHAPES := {
	"ancla":[0.10,5.0,0.0],
	"vanguardia":[0.28,4.0,0.0],
	"perseguidor":[0.46,5.0,0.16],
	"acechador":[0.88,4.0,0.68],
	"hostigador":[0.72,3.5,0.48],
	"tirador":[0.53,3.0,0.30],
	"apoyo":[0.39,6.0,0.24]
}

var role := ""
var side := 1.0
var angle := 0.0
var span := 1.0
var _steps := Footwork.new()
var _target_id := 0
var _blocked := 0.0
var _elapsed := 0.0
var _withdraw := false

func configure(spawn_id: String, creature: Dictionary, leader: bool) -> bool:
	# Canonical campaign packs only. Expedition members own their own steering.
	if spawn_id.begins_with("summon/") or spawn_id.begins_with("pack-v2/") or creature.get("wanderingBoss",false):
		return false
	var slot := spawn_id.get_slice("/",spawn_id.get_slice_count("/")-1)
	if not slot.is_valid_int() or int(slot)<0 or int(slot)>511: return false
	var family := str(creature.get("creatureId","")).get_slice("-",1)
	var row: Dictionary = Ecology.DATA.families.get(family,{})
	if row.is_empty() or not Behaviour.DATA.has(family) or not SHAPES.has(row.formationRole): return false
	if creature.get("patternId","")!=row.patternId or creature.get("role","")!=row.role: return false
	var key := Packs.pack_key(spawn_id)
	if key==spawn_id: return false
	var ordinal := int(slot)
	var shape: Array = SHAPES[row.formationRole]
	var profile: Dictionary = Behaviour.DATA[family]
	role = row.formationRole
	side = -1.0 if ((key.hash() ^ ordinal) & 1)==0 else 1.0
	# Successive pairs share a lane width, but choose opposite shoulders.
	var lane := float((ordinal >> 1)%4)/3.0
	var width := lerpf(float(shape[2]),1.0,lane)
	angle = float(shape[0])*width
	span = float(shape[1])
	if leader:
		angle *= .35
	elif creature.get("archetype","")=="élite":
		angle = minf(.88,angle+.12)
	if profile.cadence=="drift": span *= .75
	_withdraw = role=="tirador" or role=="apoyo"
	_steps.setup(spawn_id,side)
	return true

func reset() -> void:
	if _target_id==0: return
	_target_id = 0
	_elapsed = 0.0
	_blocked = 0.0
	_steps = Footwork.new()
	_steps.setup("",side)

func tick(delta: float, target_id: int) -> void:
	if _target_id!=target_id:
		reset()
		_target_id = target_id
	_elapsed = minf(5.0,_elapsed+delta)
	_blocked = maxf(0.0,_blocked-delta)
	_steps.tick(delta)

# Return a heading only. Enemy applies its existing speed, slow, stun and slide.
func direction(offset: Vector3, velocity: Vector3, reach: float) -> Vector3:
	var distance := offset.length()
	if distance<=reach or not offset.is_finite() or not is_finite(distance): return Vector3.ZERO
	var forward := offset/distance
	var bend := side*angle
	match role:
		"perseguidor":
			# Lead a crossing player, never predict the committed strike itself.
			if velocity.is_finite():
				var lateral := velocity.dot(Vector3.UP.cross(forward))
				bend = clampf(bend*.55+lateral*.075,-.75,.75)
		"hostigador":
			bend *= 1.0-smoothstep(.65,1.65,_elapsed)
		"acechador":
			bend *= 1.0-smoothstep(1.25,3.1,_elapsed)
		"apoyo":
			bend *= smoothstep(.15,.85,_elapsed)
	# Close the arc before attack range. No orbiting or permanent kiting.
	var weight := clampf((distance-reach-.35)/span,0.0,1.0)
	return forward.rotated(Vector3.UP,bend*weight)

func approach(body: CharacterBody3D, offset: Vector3, velocity: Vector3, reach: float) -> Vector3:
	if _blocked<=0.0 and body.get_slide_collision_count()>0:
		var last := body.get_last_slide_collision()
		var peer := last.get_collider() as Node
		if peer==null or not peer.is_in_group("enemies"):
			_blocked = .4
	if _blocked>0: return offset
	return _steps.approach(body,offset,direction(offset,velocity,reach))

func after_attack(body: CharacterBody3D, offset: Vector3, speed: float, hit: bool) -> void:
	if _withdraw and _target_id!=0:
		_steps.after_shot(body,offset,speed,hit)

func recovery() -> Vector3:
	return _steps.recovery() if _withdraw else Vector3.ZERO
