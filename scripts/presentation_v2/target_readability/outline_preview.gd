extends Node
## Isolated QA controller; do not attach to runtime without A approval.
const MATERIAL_SHADER = preload("res://scripts/presentation_v2/target_readability/outline_world.gdshader")
const PALETTES := {"amber": Color("#ffc252"), "cyan": Color("#67e8f9"), "dark": Color("#252039")}
var _scope: WeakRef
var _target: WeakRef
var _material: ShaderMaterial
var _owned: Dictionary = {}
var _displaced: Dictionary = {}
var _width := 0.055
var _palette := "amber"

func configure(scope: Node3D) -> bool:
	if not is_instance_valid(scope) or not scope.is_inside_tree():
		return false
	clear()
	_scope = weakref(scope)
	return true

func set_style(palette: String, width_m: float) -> bool:
	if not PALETTES.has(palette) or not is_finite(width_m) or width_m < 0.015 or width_m > 0.10:
		return false
	_palette = palette
	_width = width_m
	if _material != null:
		_material.set_shader_parameter("outline_color", PALETTES[_palette])
		_material.set_shader_parameter("width_m", _width)
	return true

func _ensure_material() -> void:
	if _material != null:
		return
	_material = ShaderMaterial.new()
	_material.shader = MATERIAL_SHADER
	_material.set_shader_parameter("outline_color", PALETTES[_palette])
	_material.set_shader_parameter("width_m", _width)

func _inside_scope(target: Node3D) -> bool:
	if _scope == null or not is_instance_valid(target) or not target.is_inside_tree() or target.is_queued_for_deletion():
		return false
	var scope := _scope.get_ref() as Node3D
	return is_instance_valid(scope) and scope.is_inside_tree() and scope.is_ancestor_of(target)

func set_target(target: Node3D) -> bool:
	if target == null:
		clear()
		return true
	if not _inside_scope(target):
		return false
	if _target != null and _target.get_ref() == target:
		refresh()
		return true
	clear()
	_target = weakref(target)
	target.tree_exiting.connect(_on_target_exiting)
	refresh()
	return true

func _on_target_exiting() -> void:
	clear()

func _collect(node: Node, result: Dictionary) -> void:
	if node is MeshInstance3D and node.mesh != null and node.is_visible_in_tree():
		result[node.get_instance_id()] = node
	for child in node.get_children():
		_collect(child, result)

func _release(id: int) -> void:
	var record: Dictionary = _owned.get(id, {})
	if record.is_empty():
		return
	var mesh := record.ref.get_ref() as MeshInstance3D
	# Do not replace an overlay applied by another owner after ours.
	if is_instance_valid(mesh) and mesh.material_overlay == _material:
		mesh.material_overlay = record.previous
	_owned.erase(id)

func refresh() -> void:
	if _target == null:
		return
	var target := _target.get_ref() as Node3D
	if not _inside_scope(target):
		clear()
		return
	_ensure_material()
	var visible := {}
	_collect(target, visible)
	for id in _owned.keys():
		var record: Dictionary = _owned[id]
		var mesh := record.ref.get_ref() as MeshInstance3D
		if not is_instance_valid(mesh):
			_owned.erase(id)
		elif mesh.material_overlay != _material:
			_displaced[id] = weakref(mesh)
			_owned.erase(id)
		elif not visible.has(id):
			_release(id)
	for id in _displaced.keys():
		if not is_instance_valid(_displaced[id].get_ref()):
			_displaced.erase(id)
	for id in visible:
		if _owned.has(id) or _displaced.has(id):
			continue
		var mesh: MeshInstance3D = visible[id]
		_owned[id] = {"ref": weakref(mesh), "previous": mesh.material_overlay}
		mesh.material_overlay = _material

func clear() -> void:
	if _target != null:
		var target := _target.get_ref() as Node3D
		if is_instance_valid(target) and target.tree_exiting.is_connected(_on_target_exiting):
			target.tree_exiting.disconnect(_on_target_exiting)
	for id in _owned.keys():
		_release(id)
	_owned.clear()
	_displaced.clear()
	_target = null

func inspection() -> Dictionary:
	return {"ownedMeshes": _owned.size(), "displacedMeshes": _displaced.size(),
		"palette": _palette, "widthM": _width, "hasTarget": _target != null}

func _exit_tree() -> void:
	clear()
