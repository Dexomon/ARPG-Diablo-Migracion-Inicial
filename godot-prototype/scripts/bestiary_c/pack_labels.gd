extends RefCounted
## Only optional affix labels participate. The target HUD, warnings, health,
## projectiles and the actor's transform are never modified by this adapter.
const Policy = preload("res://scripts/presentation_v2/dense_horde_readability/horde_readout.gd")
const GROUP := &"campaign_affixes_c"
const ANCHOR := &"affix_origin_c"
var _left := 0.0
var _last_focus := 0
var _last_zone := 0

static func register(label: Label3D) -> void:
	label.set_meta(ANCHOR,label.position)
	label.add_to_group(GROUP)

func update(zone: Node, camera: Camera3D, focused: Node, delta: float) -> void:
	if not is_instance_valid(zone) or not is_instance_valid(camera) or not camera.is_inside_tree():
		return
	var selected := focused.get_instance_id() if is_instance_valid(focused) else 0
	_left -= maxf(0.0,delta)
	if _left > 0 and _last_focus == selected and _last_zone == zone.get_instance_id():
		return
	_last_focus = selected
	_last_zone = zone.get_instance_id()
	_left = .10
	var labels := {}
	var actors := []
	var view := camera.get_viewport().get_visible_rect()
	var transform := camera.get_camera_transform()
	for child in camera.get_tree().get_nodes_in_group(GROUP):
		var label := child as Label3D
		if not is_instance_valid(label) or label.is_queued_for_deletion():
			continue
		var actor := label.get_parent() as Node3D
		if not is_instance_valid(actor) or actor.get_parent()!=zone or actor.is_queued_for_deletion():
			continue
		# Enemy owns death and dormancy visibility. Never wake it here.
		if actor.region_dormant() or not actor.health.alive() or not actor.is_visible_in_tree():
			continue
		labels[actor.get_instance_id()] = label
		actors.append(actor)
	if actors.is_empty():
		return
	var rows := Policy.capture(actors,camera,selected,{})
	var size := Vector2(1,1)
	var anchors := {}
	for row in rows:
		var label: Label3D = labels[row.id]
		var origin: Vector3 = label.get_meta(ANCHOR)
		var world: Vector3 = label.get_parent_node_3d().to_global(origin)
		row.position = null
		if camera.is_position_behind(world):
			continue
		var screen := camera.unproject_position(world)
		if not view.has_point(screen):
			continue
		var font := label.font if label.font != null else ThemeDB.fallback_font
		var extent := font.get_string_size(label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,label.font_size)
		var unit := screen.distance_to(camera.unproject_position(world+transform.basis.y*label.pixel_size))
		size = size.max((extent+Vector2.ONE*label.outline_size*2)*unit + Vector2(12,6))
		anchors[row.id] = {"point":screen,"depth":-transform.basis.z.dot(world-transform.origin)}
	for row in rows:
		if anchors.has(row.id):
			row.position = anchors[row.id].point + Vector2(0,size.y*.5)
			row.position.y = minf(row.position.y,view.end.y-0.01)
	var plan := Policy.plan(rows,view,size,6 if view.size.x < 1000 else 10)
	var kept := {}
	for entry in plan.labels:
		var label: Label3D = labels[entry.id]
		var anchor: Dictionary = anchors[entry.id]
		var center: Vector2 = entry.rect.get_center()
		# Do not associate a floating name with a distant neighbour.
		if center.distance_to(anchor.point) > size.y+6 and not entry.selected:
			continue
		label.global_position = camera.project_position(center,anchor.depth)
		kept[entry.id] = true
	for id in labels:
		var label: Label3D = labels[id]
		label.visible = kept.has(id)
