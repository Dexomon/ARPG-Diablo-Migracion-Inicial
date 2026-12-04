extends Node3D
# Optional transient feedback; no combat authority.
func flash(color: Color, radius: float) -> void:
	var mesh_instance := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = maxf(0.05, radius - 0.12)
	ring.outer_radius = radius
	mesh_instance.mesh = ring
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	mesh_instance.material_override = mat
	mesh_instance.position.y = 0.08
	add_child(mesh_instance)
	var tween := create_tween()
	tween.tween_property(mesh_instance, "scale", Vector3(1.2, 1, 1.2), 0.22)
	tween.tween_callback(mesh_instance.queue_free)
