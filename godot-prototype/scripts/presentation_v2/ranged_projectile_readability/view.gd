extends Node3D
# Replacement visual sink only: snapshots, never simulation or impact inference.
const CAP := 24
const CLASSES := {"cazador":Color("#eed39a"),"arcanista":Color("#b2a0ff"),"nigromante":Color("#91e3c0")}
const SCALE := {"normal":1.0,"contrast":1.35,"reduced":0.85}
var _slots: Dictionary = {}
var _free: Array[MeshInstance3D] = []
var _materials: Dictionary = {}
var _meshes: Dictionary = {}
var _visit := ""
var _revision := -1
func _style(n: MeshInstance3D, cls: String) -> void:
	if not _materials.has(cls):
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color = CLASSES[cls]
		_materials[cls] = mat
		if cls == "arcanista":
			var orb := SphereMesh.new()
			orb.radius = .11
			orb.height = .22
			_meshes[cls] = orb
		else:
			var dart := BoxMesh.new()
			dart.size = Vector3(.085,.085,.62) if cls == "cazador" else Vector3(.15,.15,.52)
			_meshes[cls] = dart
	n.material_override = _materials[cls]
	n.mesh = _meshes[cls]
func _node() -> MeshInstance3D:
	if not _free.is_empty():
		return _free.pop_back()
	var n := MeshInstance3D.new()
	n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	n.top_level = true
	return n
func consume(snapshot: Dictionary, preset: String = "normal") -> bool:
	if not is_inside_tree() or snapshot.get("confirmed") != true or not SCALE.has(preset):
		return false
	var visit = snapshot.get("visitId")
	var rev = snapshot.get("revision")
	var rows = snapshot.get("flights")
	if not visit is String or visit.is_empty() or not rev is int or rev < 0 or not rows is Array or rows.size() > CAP:
		return false
	if visit == _visit and rev <= _revision:
		return false
	var wanted := {}
	for r in rows:
		if not r is Dictionary or r.get("confirmed") != true:
			return false
		var id = r.get("id")
		var cls = r.get("classId")
		var pos = r.get("position")
		var heading = r.get("heading")
		if not id is String or id.is_empty() or wanted.has(id) or not cls is String or not CLASSES.has(cls):
			return false
		if not pos is Vector3 or not heading is Vector3 or not pos.is_finite() or not heading.is_finite() or Vector2(heading.x,heading.z).length_squared() < .001:
			return false
		wanted[id] = r
	if visit != _visit:
		clear()
	for id in _slots.keys():
		if not wanted.has(id):
			var old: MeshInstance3D = _slots[id]
			old.hide()
			_free.append(old)
			_slots.erase(id)
	for id in wanted:
		var r: Dictionary = wanted[id]
		var n: MeshInstance3D
		if _slots.has(id):
			n = _slots[id]
		else:
			n = _node()
			_slots[id] = n
		_style(n, r.classId)
		n.global_position = r.position
		var h: Vector3 = r.heading
		n.look_at(n.global_position + Vector3(h.x,0,h.z), Vector3.UP)
		n.scale = Vector3.ONE * float(SCALE[preset])
		n.show()
	_visit = visit
	_revision = rev
	return true
func clear() -> void:
	for n in _slots.values():
		n.hide()
		_free.append(n)
	_slots.clear()
	_visit = ""
	_revision = -1
func inspection() -> Dictionary:
	return {"active":_slots.size(),"allocated":_slots.size()+_free.size()}
