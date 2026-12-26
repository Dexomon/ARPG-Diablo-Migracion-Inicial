extends Node3D
var unlocked := false
var _ring: MeshInstance3D
var _label: Label3D

func _ready() -> void:
	_ring = MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = .65
	mesh.outer_radius = 1.1
	_ring.mesh = mesh
	_ring.position.y = .08
	add_child(_ring)
	_label = Label3D.new()
	_label.position.y = 1.3
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.font_size = 26
	add_child(_label)
	set_unlocked(false)

func set_unlocked(value: bool) -> void:
	unlocked = value
	if _ring == null: return
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#7bcb90") if value else Color("#a26b70")
	mat.emission_enabled = true
	mat.emission = mat.albedo_color
	mat.emission_energy_multiplier = 1.65 if value else 0.55
	_ring.material_override = mat
	_label.text = "Salida · E" if value else "Salida sellada"

func in_reach(actor: Node3D) -> bool:
	return is_instance_valid(actor) and actor.global_position.distance_to(global_position) <= 1.45
