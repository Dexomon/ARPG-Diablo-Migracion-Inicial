extends Node3D
## A presentation-only actor. Shared rigid geometry, private dye strip and pose.
const Roster = preload("res://scripts/towns_c/roster.gd")
const CivilianKit = preload("res://scripts/towns_c/civilian_kit.gd")
const Kit = preload("res://assets/edran_towns_c/wardrobe.glb")
static var _parts := {}
var _civil_parts := {}
var _dye: StandardMaterial3D
var _trunk: Node3D
var _head: Node3D
var _hips: Node3D
var _arms: Array[Node3D] = []
var _hands: Array[Node3D] = []
var _legs: Array[Node3D] = []
var _knees: Array[Node3D] = []
var _feet: Array[Node3D] = []
var _chat: Label3D
var _id := ""
var _cycle := 0.0
var _clock := 0.0
var _pending := 0.0
var _watch := 0.0
var _glance := 0.0
var _desired_glance := 0.0
var _welcome := 0.0
var _near := false
var _gait := 0.0
var _talk := 0.0
var _nod := 0.0
var walking := 0.0
var speaking := false
var listening := false

static func _warm() -> void:
	if not _parts.is_empty():
		return
	var kit := Kit.instantiate()
	for node in kit.find_children("*","MeshInstance3D",true,false):
		var part := node as MeshInstance3D
		_parts[str(part.name)] = part.mesh
	kit.free()

static func fixed(parent: Node3D, id: String, point: Vector3, yaw: float) -> void:
	if not Roster.FIXED.has(id):
		push_warning("Sin perfil visual para "+id)
		return
	var actor = new()
	actor.name = "Resident_"+id
	actor.position = point
	actor.rotation.y = yaw
	actor.dress(Roster.FIXED[id],id,"f" if id in CivilianKit.FIXED_F else "m")
	parent.add_child(actor)

static func _pivot(parent: Node3D, at: Vector3) -> Node3D:
	var joint := Node3D.new()
	joint.position = at
	parent.add_child(joint)
	return joint

func _part(parent: Node3D, family: String, index: int) -> void:
	var key := family+str(index)
	var instance := MeshInstance3D.new()
	instance.name = key
	instance.mesh = _civil_parts.get(family,_parts[key])
	instance.material_override = _dye
	instance.visibility_range_end = 52.0
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)

# HeroDoll passes a class instead of an NPC ID and owns its own overrides.
func dress(profile: Array, identity: String = "", sex_key: String = "", lineage: String = "human", variation: int = 0) -> void:
	if sex_key.is_empty() and identity=="traveler":
		# Unnamed rescue actors arrive with an already seeded wardrobe.
		sex_key = "f" if (hash(profile.slice(0,10)) & 1)==1 else "m"
	if not sex_key.is_empty():
		if sex_key=="f": _civil_parts = CivilianKit.resolve(profile,lineage,variation)
		set_meta("sex","m" if _civil_parts.is_empty() else "f")
		set_meta("lineage",lineage)
	_warm()
	_id = identity
	_clock = (float(profile[0])+float(profile[1])*.61) * .42
	_cycle = fmod(_clock,TAU)
	var dyes := Roster.dyes(profile)
	var strip := Image.create_empty(dyes.size(),1,false,Image.FORMAT_RGB8)
	for i in dyes.size():
		strip.set_pixel(i,0,Color(dyes[i]))
	_dye = StandardMaterial3D.new()
	_dye.albedo_texture = ImageTexture.create_from_image(strip)
	_dye.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	_dye.roughness = .84
	var build: float = Roster.BUILD[profile[2]]
	scale = Vector3(build,1.0,1.0)*float(profile[10])
	_hips = _pivot(self,Vector3.UP*.87)
	_trunk = _pivot(_hips,Vector3.ZERO)
	_part(_trunk,"body",profile[2])
	_part(_trunk,"top",profile[3])
	_part(_trunk,"accessory",profile[9])
	_part(_hips,"lower",profile[4])
	_head = _pivot(_trunk,Vector3(0,.598,.008))
	_part(_head,"face",profile[0])
	if _civil_parts.is_empty() or lineage=="human":
		_part(_head,"haircut",profile[1])
	for side in [-1,1]:
		var shoulder := _pivot(_trunk,Vector3(side*.245,.49,0))
		var elbow := _pivot(shoulder,Vector3(0,-.30,0))
		_part(shoulder,"arm",profile[5])
		_part(elbow,"wrist",profile[5])
		_arms.append(shoulder)
		_hands.append(elbow)
		var hip := _pivot(_hips,Vector3(side*.107,0,0))
		var knee := _pivot(hip,Vector3(0,-.39,0))
		var ankle := _pivot(knee,Vector3(0,-.36,0))
		_part(hip,"leg",profile[6])
		_part(knee,"calf",profile[7])
		_part(ankle,"shoe",profile[8])
		_legs.append(hip)
		_knees.append(knee)
		_feet.append(ankle)
	_civil_parts.clear()
	_pose(.01)

func _process(delta: float) -> void:
	_pending += delta
	if _pending < .032:
		return
	var dt := minf(.12,_pending)
	_pending = 0
	var camera := get_viewport().get_camera_3d()
	if camera != null:
		# Expedition camera sits 31.24 m from its target before any horizontal offset.
		if camera.global_position.distance_squared_to(global_position) > 54.0*54.0:
			return
		if not camera.is_position_in_frustum(global_position+Vector3.UP):
			return
	if not _id.is_empty():
		_look_at_visitor(dt)
	_pose(dt)

func _look_at_visitor(dt: float) -> void:
	_watch -= dt
	_welcome = maxf(0,_welcome-dt)
	if _watch <= 0:
		_watch = .24
		_desired_glance = 0
		var visitor := get_tree().get_first_node_in_group("player") as Node3D
		var nearby := false
		if visitor != null:
			var relative := to_local(visitor.global_position)
			nearby = relative.z > -.3 and relative.length_squared() < (81 if not _near else 100)
			if nearby:
				_desired_glance = clampf(atan2(relative.x,relative.z),-.84,.84)
				if not _near:
					_welcome = 1.2
		_near = nearby
	_glance = move_toward(_glance,_desired_glance,dt*2.7)

func _pose(dt: float) -> void:
	_clock += dt
	_gait = move_toward(_gait,clampf(walking,0,1),dt*5)
	_talk = move_toward(_talk,1.0 if speaking else 0.0,dt*5)
	_nod = move_toward(_nod,1.0 if listening else 0.0,dt*4)
	_cycle = fmod(_cycle+dt*walking*TAU/1.31,TAU)
	var beat := sin(_clock*2.3)
	var stride := cos(_cycle)*_gait
	var elbow := .42+.21*sin(_clock*4)
	_hips.position.y = .865-.054*stride*stride+.005*beat
	_hips.rotation.y = -.074*stride
	_trunk.rotation = Vector3(.025+.078*_gait+.027*beat,.19*stride+.12*_talk*beat,.026*stride)
	_head.rotation = Vector3(.07*sin(_clock*1.8)+.16*_nod*sin(_clock*5.6),
		.24*sin(_clock*.92)*(1.0-_gait),.09*_talk*beat)
	for i in 2:
		var side := -1 if i==0 else 1
		var step := side*stride
		var flex := (.26-.26*side*sin(_cycle))*_gait
		_legs[i].rotation.x = -.43*step-.5*flex
		_knees[i].rotation.x = flex
		_feet[i].rotation.x = .38*step-.50*flex
		_arms[i].rotation = Vector3(.38*step-.025*beat,0,side*(.15+.05*absf(step)))
		_hands[i].rotation.x = -.16-.15*_gait
	if _id.is_empty():
		_arms[0].rotation.x -= _talk*elbow
		_arms[0].rotation.z -= _talk*(.27+.19*beat)
		_hands[0].rotation.x -= _talk*(.9+.24*beat)
		_arms[1].rotation.x -= _talk*(.21-.15*beat)
		if speaking and _chat == null:
			_chat = Label3D.new()
			_chat.position.y = 2.13
			_chat.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			_chat.font_size = 38
			_chat.pixel_size = .015
			_chat.outline_size = 9
			_chat.modulate = Color("#f3e2af")
			_chat.visibility_range_end = 48.0
			add_child(_chat)
		if _chat != null:
			_chat.visible = speaking
			if speaking:
				var dots := "·".repeat(1+int(_clock*3)%3)
				if _chat.text != dots:
					_chat.text = dots
		return
	var greeting := sin(PI*_welcome/1.2)
	_head.rotation.y = _glance if _near else _head.rotation.y+_glance
	_head.rotation.x += .21*greeting
	match _id:
		"herrero","armero","training_keeper":
			var lift := pow(maxf(0,sin(_clock*2.85)),2)
			_hands[0].rotation.x -= .66+.66*lift
			_arms[0].rotation.x -= .25+.55*lift
			_arms[1].rotation.x -= .55
			_trunk.rotation.x += .16-.1*lift
		"joyero","mapa","sacerdote":
			_head.rotation.x += .26
			for i in 2:
				_arms[i].rotation.x -= .42
				_hands[i].rotation.x -= 1.32+.09*beat
				_arms[i].rotation.y = .37 if i==0 else -.37
		_:
			_arms[1].rotation.x -= .22+.2*beat+.8*greeting
			_hands[1].rotation.x -= .76+elbow
			_arms[1].rotation.z += .27+.21*beat
