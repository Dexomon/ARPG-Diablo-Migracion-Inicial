extends Node3D
## Shared presentation and physical footprint for the Refugio and its four rooms.
const Architecture = preload("res://scripts/world_detail/architecture.gd")
var terrain := StaticBody3D.new()
var _cutaways: Array[MeshInstance3D] = []
var _smoke := {}
var _wash: StandardMaterial3D
var _hero: Node3D
var _elapsed := 0.0
var _phase := 0.0
var _fire: OmniLight3D

func install(scene: PackedScene, plan: Dictionary, width: float, depth: float) -> void:
	var art := scene.instantiate() as Node3D
	add_child(art)
	terrain.collision_layer = 1
	terrain.collision_mask = 0
	add_child(terrain)
	block(Vector3(0,-.22,0),Vector3(width,.44,depth))
	for row in plan.solids:
		block(Vector3(row[0],row[4]*.5,row[1]),Vector3(row[2],row[4],row[3]))
	for row in plan.lights:
		var light := OmniLight3D.new()
		light.light_color = Color(row[3])
		light.light_energy = .84
		light.omni_range = 5.4
		light.position = Vector3(row[0],row[1],row[2])
		add_child(light)
		if row[3]=="ff7631": _fire = light
	_wash = StandardMaterial3D.new()
	_wash.vertex_color_use_as_albedo = true
	_wash.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_wash.albedo_color = Color(1,1,1,.17)
	for child in art.find_children("*","MeshInstance3D",true,false):
		var part := child as MeshInstance3D
		var key := str(part.name)
		Architecture.finish_part(part)
		if plan.has("occluders"):
			if key in plan.occluders or key.begins_with("Wall") or key.begins_with("Watch") or key in ["South","ruins","crypt","caverns"]:
				_cutaways.append(part)
			if key.begins_with("Pine"): part.visibility_range_end = 34
		elif key.begins_with("pillar") or key.begins_with("banner"):
			_cutaways.append(part)
	for row in plan.get("smoke",[]):
		_chimney(row)
	if _cutaways.is_empty() and _fire==null: set_process(false)

func block(at: Vector3, size: Vector3) -> void:
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.position = at
	collider.shape = shape
	terrain.add_child(collider)

func _chimney(row: Array) -> void:
	var emitter := CPUParticles3D.new()
	emitter.position = Vector3(row[1],row[2],row[3])
	emitter.amount = 9
	emitter.lifetime = 3.1
	emitter.preprocess = 2.5
	emitter.direction = Vector3(.28,1,.08)
	emitter.spread = 9
	emitter.initial_velocity_min = .74
	emitter.initial_velocity_max = 1.1
	emitter.gravity = Vector3(.31,.0,.06)
	emitter.scale_amount_min = .48
	emitter.scale_amount_max = 1.22
	var fade := Gradient.new()
	fade.colors = PackedColorArray([Color(.73,.67,.61,.29),Color(.58,.61,.68,0)])
	emitter.color_ramp = fade
	var mist := StandardMaterial3D.new()
	mist.vertex_color_use_as_albedo = true
	mist.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var puff := SphereMesh.new()
	puff.radial_segments = 6
	puff.rings = 3
	puff.material = mist
	emitter.mesh = puff
	emitter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(emitter)
	_smoke[row[0]] = emitter

func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed < .065: return
	_phase += _elapsed
	_elapsed = 0
	if _fire!=null:
		_fire.light_energy = 1.58+.22*sin(_phase*8)+.14*sin(_phase*19)
	if not is_instance_valid(_hero):
		_hero = get_tree().get_first_node_in_group("player") as Node3D
	var camera := get_viewport().get_camera_3d()
	if _hero==null or camera==null or not _hero.is_inside_tree(): return
	# Parallel rays, as the campaign camera is orthographic. Only fade what
	# actually overlaps the player, leaving a hint of the solid footprint.
	var origin := _hero.global_position + Vector3.UP*.36
	var eye := origin + camera.global_basis.z*16
	for part in _cutaways:
		var bounds := part.get_aabb().grow(.33)
		var hidden: bool = bounds.intersects_segment(part.to_local(origin),part.to_local(eye)) != null
		if hidden == (part.material_override!=null): continue
		part.material_override = _wash if hidden else null
		var key := str(part.name)
		if _smoke.has(key): _smoke[key].visible = not hidden
