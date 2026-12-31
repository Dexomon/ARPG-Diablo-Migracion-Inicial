extends "res://scripts/towns_c/citizen.gd"
## The lobby and the live character use the same mannequin and poses.
const Look = preload("res://scripts/character/appearance.gd")
const BattleAttire = preload("res://scripts/character/battle_attire.gd")
const Heroines = preload("res://scripts/character/heroine_kit.gd")
const Motion = preload("res://scripts/hero_motion_c/rig.gd")
const Form = preload("res://scripts/integration_c/encargo_hero_form.gd")
const Accent = preload("res://scripts/integration_c/encargo_hero_motion.gd")
var _form: Form
var animator := AnimationPlayer.new()
var motion := Motion.new()
var _look := {}
var _worn: Array = []
var _pieces := {}
var _materials := {}
var _ring := MeshInstance3D.new()

func _ready() -> void:
	set_process(false)

func _pose(_dt: float) -> void:
	# The hero's animation bank owns every joint, including when paused.
	pass

func _part(parent: Node3D, family: String, index: int) -> void:
	super._part(parent,family,index)
	var piece := parent.get_child(-1) as MeshInstance3D
	if not _pieces.has(family): _pieces[family] = []
	_pieces[family].append(piece)
	if family in ["shoe","calf","wrist"]:
		if not _materials.has(family): _materials[family] = _dye.duplicate()
		piece.material_override = _materials[family]

func build(look: Dictionary, worn: Array = []) -> void:
	dress(Look.STYLES[look.cls],look.cls)
	_hips.name = "HeroRig"
	_trunk.name = "torso"
	_head.name = "head"
	for i in 2:
		var side := "R" if i==0 else "L"
		_arms[i].name = "arm"+side
		_hands[i].name = "forearm"+side
		_legs[i].name = "leg"+side
		_knees[i].name = "shin"+side
		_feet[i].name = "foot"+side
		_pivot(_hands[i],Vector3(0,-.307,.018)).name = "hand"+side
	_materials.body = _dye
	for material in _materials.values(): material.albedo_texture = null
	# Small signet on the left glove. Follows the hand instead of the held item.
	var seal := CylinderMesh.new()
	seal.radial_segments = 8
	seal.height = .014
	seal.top_radius = .024
	seal.bottom_radius = .03
	_ring.mesh = seal
	_ring.rotation.x = PI*.5
	_ring.position = Vector3(.012,-.302,.104)
	_hands[1].add_child(_ring)
	var enamel := StandardMaterial3D.new()
	enamel.metallic = .42
	enamel.roughness = .32
	_ring.material_override = enamel
	var key := Look.lineage(look)
	if key!="human":
		_form = Form.new()
		_form.install(self,key)
	update_look(look,worn)
	add_child(animator)
	if not motion.install(self,animator,_id):
		push_error("No se pudo animar el modelo de "+_id)
		return
	_add_defeat()
	if _form!=null:
		Accent.apply(animator,key,_form.tail)

func _add_defeat() -> void:
	# Reviving blends out of the fall, even if the last clip finished.
	for key in animator.get_animation_list():
		var active := animator.get_animation(key)
		var upright := active.add_track(Animation.TYPE_ROTATION_3D)
		active.track_set_path(upright,^"HeroRig")
		active.rotation_track_insert_key(upright,0.0,Quaternion.IDENTITY)
	var collapse := Animation.new()
	collapse.length = .66
	var rot := collapse.add_track(Animation.TYPE_ROTATION_3D)
	var pos := collapse.add_track(Animation.TYPE_POSITION_3D)
	for track in [rot,pos]: collapse.track_set_path(track,^"HeroRig")
	for frame in [[0.0,0.0,.87],[.22,-.31,.81],[.55,-PI*.5,.195],[.66,-PI*.5,.17]]:
		collapse.rotation_track_insert_key(rot,frame[0],Quaternion(Vector3.RIGHT,frame[1]))
		collapse.position_track_insert_key(pos,frame[0],Vector3.UP*frame[2])
	var library := AnimationLibrary.new()
	library.add_animation(&"defeat",collapse)
	animator.add_animation_library(&"",library)

func wear(worn: Array) -> void:
	if _worn!=worn: update_look(_look,worn)

func update_look(look: Dictionary, worn: Array) -> void:
	if look.cls!=_id or (_look==look and _worn==worn): return
	var repaint: bool = _look.get("colors")!=look.colors
	_look = look.duplicate(true)
	_worn = worn.duplicate()
	_ring.visible = worn.has("anillo")
	var outfit := Look.outfit(look,worn)
	scale.x = Roster.BUILD[look.build]*scale.y
	if _form!=null and _form.tail!=null and outfit.accessory in [8,9]:
		outfit.accessory = 4
	for family in _pieces:
		var mesh: Mesh = _parts[family+str(outfit[family])]
		for piece in _pieces[family]: piece.mesh = mesh
	if _form!=null: _form.fit(self,look,worn)
	if Look.sex(look)=="f":
		Heroines.apply(_pieces,look,outfit,Look.lineage(look),worn.has("pecho"))
	BattleAttire.apply(_pieces,look,worn)
	if repaint: _paint(look.colors)

func _paint(c: Dictionary) -> void:
	var enamel := _ring.material_override as StandardMaterial3D
	enamel.albedo_color = Color(c.trim).lightened(.32)
	var dyes := Roster.dyes(Look.STYLES[_id])
	dyes[0] = c.skin
	dyes[1] = c.hair
	dyes[2] = c.cloth
	dyes[3] = c.pants
	dyes[4] = c.trim
	dyes[10] = c.armor
	dyes[15] = Color(c.armor).lightened(.34).to_html(false)
	for family in _materials:
		var colors := dyes.duplicate()
		if family=="shoe": colors[12] = c.shoes
		elif family=="calf":
			for i in [7,10,12]: colors[i] = c.boots
		elif family=="wrist":
			for i in [5,10]: colors[i] = c.gloves
		var strip := Image.create_empty(colors.size(),1,false,Image.FORMAT_RGB8)
		for i in colors.size(): strip.set_pixel(i,0,Color(colors[i]))
		var mat: StandardMaterial3D = _materials[family]
		# Reuse the four private textures during continuous colour changes.
		if mat.albedo_texture==null:
			mat.albedo_texture = ImageTexture.create_from_image(strip)
		else:
			(mat.albedo_texture as ImageTexture).update(strip)
