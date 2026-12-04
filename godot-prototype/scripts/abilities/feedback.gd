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


# Actual applied damage (or a missed committed swing), independent of animation.
func damage_number(amount: int, color: Color, height: float) -> void:
	if amount > 0: combat_text(str(amount), color, height)

func combat_text(value: String, color: Color, height: float) -> void:
	var existing := get_children().filter(func(n): return n is Label3D and not n.is_queued_for_deletion())
	if existing.size() >= 5: return
	var label := Label3D.new()
	label.text = value
	label.font_size = 44
	label.outline_size = 10
	label.modulate = color
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.pixel_size = 0.006
	label.position = Vector3(0.0,height + 0.18 * existing.size(),0.0)
	add_child(label)
	var tween := label.create_tween().set_parallel(true)
	tween.tween_property(label,"position:y",label.position.y+0.75,0.72)
	tween.tween_property(label,"modulate:a",0.0,0.72).set_delay(0.12)
	tween.chain().tween_callback(label.queue_free)
