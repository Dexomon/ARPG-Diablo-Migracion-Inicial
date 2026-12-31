extends "res://scripts/towns_c/citizen.gd"
## Keep the original citizen's outfit, dye strip, joint hierarchy and locomotion.
const Lineages = preload("res://scripts/integration_c/encargo_lineages.gd")
const Kin = preload("res://assets/edran_lineages_c/kin.glb")
static var _sculptures := {}
var _tail: MeshInstance3D
var _staff: MeshInstance3D
var name_height := 2.4

static func _cache_kin() -> void:
	if not _sculptures.is_empty():
		return
	var kit := Kin.instantiate()
	for node in kit.find_children("*","MeshInstance3D",true,false):
		var part := node as MeshInstance3D
		_sculptures[str(part.name)] = part.mesh
	kit.free()

func _attach(parent: Node3D, key: String) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = key
	part.mesh = _sculptures[key]
	part.material_override = _dye
	part.visibility_range_end = 52.0
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part

func dress_local(outfit: Array, key: String, variation: int, sex_key: String = "m") -> void:
	if key=="human":
		dress(outfit,"",sex_key)
		return
	var look: Dictionary = Lineages.LOOKS[key]
	var profile := outfit.duplicate()
	profile[2] = look.build
	profile[10] = float(look.scale)*(1.0+float(variation%3-1)*.025)
	profile[11] = look.skin[variation%2]
	profile[12] = look.hair[(variation >> 1)%2]
	# Keep the back clear of packs when there is a moving tail.
	if key in ["mavari","drakhen","zareth"] and profile[9] in [8,9]:
		profile[9] = 4
	if key=="tharun":
		profile[10] = 3.0
		profile[3] = 1
		profile[5] = 1
		profile[9] = 6
	dress(profile,"",sex_key,key,variation)
	_cache_kin()
	if get_meta("sex")=="m":
		for child in _head.get_children():
			child.free()
		var bare := variation%2==1 and _sculptures.has(key+"Plain")
		_attach(_head,key+("Plain" if bare else "Head"))
	if _sculptures.has(key+"Mantle"):
		_attach(_trunk,key+"Mantle")
	if _sculptures.has(key+"Tail"):
		_tail = _attach(_hips,key+"Tail")
		_tail.position = Vector3(0,.04,-.118)
	if key=="vaelun":
		for foot in _feet:
			for shoe in foot.get_children():
				shoe.free()
			_attach(foot,"vaelunHoof")
	if key=="durgan":
		scale.x *= 1.18
		scale.z *= 1.12
		for hand in _hands:
			hand.scale = Vector3(1.16,1,1.16)
	elif key=="grivak":
		scale.x *= .93
		_head.scale = Vector3.ONE*1.17
	elif key=="gharok":
		scale.x *= 1.08
	elif key=="tharun":
		_staff = _attach(_hands[0],"tharunRod")
		_staff.position = Vector3(0,-.304,.081)
	name_height = 2.54 if key!="tharun" else 2.22

func _pose(dt: float) -> void:
	super._pose(dt)
	if _staff!=null:
		# The left forearm holds the survey rod forward throughout the dialogue.
		_arms[0].rotation = Vector3(.06,0,-.165)
		_hands[0].rotation.x = -1.56
		_staff.rotation.x = 1.5
		_staff.rotation.z = .165
		_arms[1].rotation.x -= .42*_talk
	if _tail!=null:
		_tail.rotation.y = .31*sin(_clock*1.62)+.2*_gait*cos(_cycle)
		_tail.rotation.x = .055*cos(_clock*2.7)+.09*_gait
