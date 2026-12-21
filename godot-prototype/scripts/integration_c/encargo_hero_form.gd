extends RefCounted
## Private attachments on the existing hero rig. No change to collision or hand sockets.
const Roster = preload("res://scripts/towns_c/roster.gd")
const Kin = preload("res://assets/edran_lineages_c/kin.glb")
const Lineages = preload("res://scripts/integration_c/encargo_lineages.gd")
static var _library := {}
var tail: MeshInstance3D
var _collar: MeshInstance3D
var _band: MeshInstance3D
var _earrings: Array[MeshInstance3D] = []
var _gold := StandardMaterial3D.new()
var _key: String

static func _warm() -> void:
	if not _library.is_empty(): return
	var kit := Kin.instantiate()
	for part in kit.find_children("*","MeshInstance3D",true,false):
		_library[str(part.name)] = part.mesh
	kit.free()

static func _piece(parent: Node3D, mesh: Mesh, dye: Material) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = dye
	part.visibility_range_end = 52
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part

func install(actor, key: String) -> void:
	_warm()
	_key = key
	if _library.has(key+"Mantle"):
		_collar = _piece(actor._trunk,_library[key+"Mantle"],actor._dye)
	if _library.has(key+"Tail"):
		tail = _piece(actor._hips,_library[key+"Tail"],actor._dye)
		tail.name = "Tail"
		tail.position = Vector3(0,.04,-.118)
	var ring := TorusMesh.new()
	ring.inner_radius = .159
	ring.outer_radius = .19
	ring.rings = 18
	ring.ring_segments = 6
	_gold.metallic = .64
	_gold.roughness = .36
	_band = _piece(actor._head,ring,_gold)
	_band.position.y = .224
	for s in [-1,1]:
		var gem := _piece(actor._head,ring,_gold)
		gem.position = Vector3(.16*s,.074,.016)
		gem.rotation.x = PI*.5
		gem.scale = Vector3.ONE*.21
		_earrings.append(gem)

func fit(actor, look: Dictionary, worn: Array) -> void:
	var form: Dictionary = Lineages.LOOKS[_key]
	# Compress extreme heights for the shared navigation footprint and camera.
	var height := clampf(float(form.scale),.76,1.38)
	if _key=="durgan": height = .8
	var width: float = Roster.BUILD[look.build]
	if _key in ["durgan","gharok"]: width *= 1.09
	actor.scale = Vector3(width*height,height,height)
	var alternative := str(_key)+"Plain"
	var bare: bool = look.face==1 and _library.has(alternative)
	actor._pieces.face[0].mesh = _library[alternative if bare else _key+"Head"]
	actor._pieces.haircut[0].hide()
	var narrower: bool = not bare and look.face==1
	actor._head.scale = Vector3(.91,1.06,1.02) if narrower else Vector3.ONE
	if _key=="grivak": actor._head.scale *= 1.17
	if _key=="vaelun" and not worn.has("botas"):
		for shoe in actor._pieces.shoe:
			shoe.mesh = _library.vaelunHoof
			shoe.material_override = actor._dye
	elif _key=="vaelun":
		for shoe in actor._pieces.shoe:
			shoe.material_override = actor._materials.shoe
	if _collar!=null: _collar.visible = not worn.has("pecho")
	# An open brow guard keeps crests, antennae and antlers visible.
	var helmet: bool = look.helmet and worn.has("casco")
	_gold.albedo_color = Color(look.colors.armor if helmet else look.colors.trim).lightened(.23)
	_band.visible = helmet or look.haircut==1
	_band.scale = Vector3(1.1,2.5,1.1) if helmet else Vector3.ONE
	for earring in _earrings:
		earring.visible = not helmet and look.haircut==2
