extends Node3D
## Isolated preview only; never receives a live player, item resource or save.
const Catalog = preload("res://scripts/equipment_presentation/catalog.gd")
const Classes = preload("res://scripts/class_presentation/catalog.gd")
const Geometry = preload("res://scripts/equipment_presentation/geometry.gd")
const SLOTS := ["arma","casco","pecho","guantes","botas","anillo","amuleto"]
const COLORS := {"común":"#b8b2a7","poco común":"#90bc92","épico":"#b19adf","legendario":"#e5aa59","mítico":"#db7296","primordial":"#ee8973"}
const MANIFEST := "res://assets/edran_equipment_v2/manifest.json"
const CREST := "res://assets/edran_equipment_v2/crest.svg"
var _manifest: Dictionary = {}
var _catalog := Catalog.new()
var _stage: Node3D
var _character: Node3D
var _animation: AnimationPlayer
var _snapshot: Dictionary = {}
var _states: Dictionary = {}
var _added: Array[Node3D] = []
var _references: Array[Node3D] = []
var _materials: Dictionary = {}
var _stage_ornament := false
var _class_available := false
var _baseline := 0
func _ready() -> void:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	if parsed is Dictionary and parsed.get("schema") == "edran-class-equipment-2": _manifest = parsed

func _validate(raw: Dictionary) -> Dictionary:
	if not raw.get("profileId") is String or raw.profileId.is_empty() or raw.profileId.length()>128: return {}
	if not raw.get("revision") is int or raw.revision < 0: return {}
	if not raw.get("classId") is String or Classes.describe(raw.classId).is_empty(): return {}
	if not _manifest.get("classes",{}).has(raw.classId) or not raw.get("equipment") is Dictionary: return {}
	if not raw.get("reducedMotion",false) is bool or not raw.get("shieldOrnament",false) is bool: return {}
	if raw.get("shieldOrnament",false) and raw.classId!="paladín": return {}
	var equipment: Dictionary = {}
	for slot in raw.equipment:
		if slot not in SLOTS or not raw.equipment[slot] is Dictionary: return {}
		var item: Dictionary = raw.equipment[slot]
		if not item.get("baseId") is String or not item.get("rarity") is String or not COLORS.has(item.rarity): return {}
		var row := Catalog.describe(item.baseId,slot)
		if row.is_empty() or raw.classId not in row.classes: return {}
		equipment[slot]={"baseId":item.baseId,"rarity":item.rarity}
	return {"profileId":raw.profileId,"revision":raw.revision,"classId":raw.classId,"equipment":equipment,
		"reducedMotion":raw.get("reducedMotion",false),"shieldOrnament":raw.get("shieldOrnament",false)}

func configure(raw: Dictionary) -> bool:
	if not is_node_ready(): return false
	var next := _validate(raw)
	if next.is_empty(): return false
	if next.profileId==_snapshot.get("profileId"):
		if next.revision<int(_snapshot.revision): return false
		if next.revision==_snapshot.revision:
			return next==_snapshot
	# A revision is scoped to the currently shown profile; caller supplies authority.
	_release()
	_snapshot=next
	_stage=Node3D.new()
	_stage.name="EquipmentPreviewV2"
	add_child(_stage)
	var data: Dictionary = _manifest.classes[next.classId]
	var model_path: String = Classes.describe(next.classId).referenceModelPath
	if data.modelPath==model_path and ResourceLoader.exists(model_path,"PackedScene"):
		var packed := load(model_path) as PackedScene
		if packed!=null:
			var instance := packed.instantiate()
			if instance is Node3D:
				_character=instance
				_stage.add_child(_character)
			else: instance.free()
	if is_instance_valid(_character):
		var geo := Geometry.meshes(_character,_character)
		if geo.has and geo.bounds.size.y>0.01:
			var scale_factor:=2.05/float(geo.bounds.size.y)
			_character.scale=Vector3.ONE*scale_factor
			_character.position.y=-geo.bounds.position.y*scale_factor
			_character.rotation.y=-PI/2.0
			_class_available=true
			_baseline=int(geo.triangles)
			_animation=_animation_for(_character)
		else:
			_character.free()
			_character=null
	for slot in SLOTS:
		var item: Dictionary = next.equipment.get(slot,{})
		if item.is_empty(): continue
		var mode: String = "reference"
		var reason: String = "missing_or_unverified_rigid_anchor"
		if _class_available:
			if slot=="arma" and _weapon(item,data):
				mode="rigid_weapon_candidate"
				reason=""
			elif slot in ["casco","pecho","guantes","botas"] and _armor_accent(slot,item):
				mode="rigid_armor_accent"
				reason="baked_geometry_retained_not_skinned"
			elif slot in ["anillo","amuleto"] and _jewel(slot,item):
				mode="ornament_candidate"
				reason="not_a_unique_item_model"
		if mode=="reference":
			if not _reference(slot,item): reason="no_model_or_character"
		_states[slot]={"baseId":item.baseId,"rarity":item.rarity,"mode":mode,"reason":reason}
	# Hide original weapon only when the exact embedded branches are known, including an empty slot.
	if _class_available and not next.equipment.has("arma"):
		var anchors:=_weapon_anchors(data)
		for anchor in anchors: anchor.hide()
	if _class_available and next.shieldOrnament: _stage_ornament=_shield()
	if not next.reducedMotion: play_clip("idle")
	return true

func _find(node: Node, needle: String, out: Array[Node3D]) -> void:
	if node is Node3D and String(node.name)==needle: out.append(node)
	for child in node.get_children(): _find(child,needle,out)
func _anchor(name: String) -> Node3D:
	if not is_instance_valid(_character): return null
	var found: Array[Node3D]=[]
	_find(_character,name,found)
	return found[0] if found.size()==1 else null
func _direct(parent: Node3D, needle: String) -> Node3D:
	if parent==null: return null
	var found: Array[Node3D]=[]
	for child in parent.get_children():
		# Godot may suffix duplicate sibling names; accept only exact or numeric import suffix.
		if child is Node3D:
			var name:=String(child.name)
			var suffix:=name.substr(needle.length()) if name.begins_with(needle) else ""
			if name==needle or (name.begins_with(needle) and suffix.is_valid_int()): found.append(child)
	return found[0] if found.size()==1 else null
func _weapon_anchors(data: Dictionary) -> Array[Node3D]:
	var anchors: Array[Node3D]=[]
	for row in data.weaponAnchors:
		var node:=_direct(_anchor(row[0]),row[1])
		if node==null: return []
		anchors.append(node)
	return anchors

func _material(rarity: String) -> StandardMaterial3D:
	if not _materials.has(rarity):
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(COLORS[rarity])
		m.metallic=0.38
		m.roughness=0.65
		_materials[rarity]=m
	return _materials[rarity]

func _weapon(item: Dictionary, data: Dictionary) -> bool:
	var anchors:=_weapon_anchors(data)
	if anchors.is_empty(): return false
	if item.baseId not in data.weaponCandidates:
		for anchor in anchors: anchor.hide()
		return false
	var nodes: Array[Node3D]=[]
	for anchor in anchors:
		var scale_axes:=anchor.global_basis.get_scale()
		if not scale_axes.is_finite() or minf(absf(scale_axes.x),minf(absf(scale_axes.y),absf(scale_axes.z)))<0.00001:
			for node in nodes: node.free()
			return false
		var node:=_catalog.instantiate_model(item.baseId,"arma")
		if node==null:
			for staged in nodes: staged.free()
			for original in anchors: original.hide()
			return false
		nodes.append(node)
	for i in range(anchors.size()):
		var anchor:=anchors[i]
		for child in anchor.get_children():
			if child is Node3D: child.hide()
		var node:=nodes[i]
		anchor.add_child(node)
		var inherited:=anchor.global_basis.get_scale()
		var scale_factor:=_character.scale.x
		node.basis=Basis.from_scale(Vector3(scale_factor/inherited.x,scale_factor/inherited.y,scale_factor/inherited.z))*Basis(Vector3.UP,PI/2.0)
		_tint(node,item.rarity)
		_added.append(node)
	return true

func _tint(node: Node, rarity: String) -> void:
	if node is MeshInstance3D and node.mesh!=null:
		for i in range(node.mesh.get_surface_count()):
			var old: Material = node.get_active_material(i)
			if old is StandardMaterial3D:
				var mat:=old.duplicate() as StandardMaterial3D
				mat.albedo_color=mat.albedo_color.lerp(Color(COLORS[rarity]),0.28)
				node.set_surface_override_material(i,mat)
	for child in node.get_children(): _tint(child,rarity)

func _armor_accent(slot: String, item: Dictionary) -> bool:
	# Reuse actual baked rigid surface positions, not fake skinned weights.
	var pairs: Array=[]
	match slot:
		"casco":
			var head:=_anchor("head")
			if head==null: return false
			for name in _manifest.classes[_snapshot.classId].headNames:
				var mesh:=_direct(head,name)
				if mesh is MeshInstance3D: pairs.append(mesh)
		"pecho":
			var mesh:=_direct(_anchor("torso"),"coraza")
			if mesh is MeshInstance3D: pairs.append(mesh)
		"guantes":
			for side in ["handR","handL"]:
				var mesh:=_direct(_anchor(side),"mano")
				if not mesh is MeshInstance3D: return false
				pairs.append(mesh)
		"botas":
			for side in ["footR","footL"]:
				var mesh:=_direct(_anchor(side),"bota")
				if not mesh is MeshInstance3D: return false
				pairs.append(mesh)
	if pairs.is_empty(): return false
	# Per-instance material override on the isolated character; zero extra triangles.
	for part in pairs: _tint(part,item.rarity)
	# Original 013D piece remains available as a separated true-geometry reference.
	_reference(slot,item)
	return true

func _jewel(slot: String,item: Dictionary) -> bool:
	var anchor:=_anchor("handL" if slot=="anillo" else "torso")
	if anchor==null: return false
	var ring:=MeshInstance3D.new()
	var torus:=TorusMesh.new()
	torus.inner_radius=0.42 if slot=="anillo" else 0.7
	torus.outer_radius=0.56 if slot=="anillo" else 0.95
	torus.rings=12
	torus.ring_segments=8
	ring.mesh=torus
	ring.material_override=_material(item.rarity)
	anchor.add_child(ring)
	ring.position=Vector3(0.6,-1.2,0) if slot=="anillo" else Vector3(4.7,6.0,0)
	ring.rotation.z=PI/2.0 if slot=="amuleto" else 0.0
	_added.append(ring)
	return true

func _shield() -> bool:
	var anchor:=_anchor("handL")
	if anchor==null: return false
	# A ceremonial plaque preview, not an offhand item or combat collider.
	var plaque:=MeshInstance3D.new()
	var mesh:=BoxMesh.new()
	mesh.size=Vector3(0.32,4.4,3.6)
	plaque.mesh=mesh
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("#273445")
	mat.metallic=0.25
	plaque.material_override=mat
	anchor.add_child(plaque)
	plaque.position=Vector3(1.9,0,0)
	if ResourceLoader.exists(CREST,"Texture2D"):
		var tex:=load(CREST) as Texture2D
		if tex!=null:
			var face:=Sprite3D.new()
			face.texture=tex
			face.pixel_size=0.045
			face.rotation.y=PI/2.0
			face.position.x=0.19
			plaque.add_child(face)
	_added.append(plaque)
	return true

func _reference(slot: String,item: Dictionary) -> bool:
	var node:=_catalog.instantiate_model(item.baseId,slot)
	if node==null: return false
	_stage.add_child(node)
	var box: AABB=Geometry.meshes(node,node).bounds
	var factor:=0.45/maxf(0.01,maxf(box.size.x,maxf(box.size.y,box.size.z)))
	node.scale=Vector3.ONE*factor
	node.position=Vector3(1.15,0.32+0.52*float(_references.size()),0)-box.get_center()*factor
	_tint(node,item.rarity)
	_references.append(node)
	return true

func _animation_for(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer: return node
	for child in node.get_children():
		var found:=_animation_for(child)
		if found!=null: return found
	return null
func play_clip(semantic: String) -> bool:
	if _snapshot.get("reducedMotion",false) or not is_instance_valid(_animation) or semantic not in ["idle","walk","attack","dodge","defeat"]: return false
	for name in _animation.get_animation_list():
		if String(name).ends_with("/"+semantic) or String(name).ends_with("_"+semantic) or String(name)==semantic:
			_animation.play(name)
			return true
	return false

func inspection() -> Dictionary:
	var triangles:=0
	if is_instance_valid(_stage): triangles=int(Geometry.meshes(_stage,_stage).triangles)
	return {"snapshot":_snapshot.duplicate(true),"states":_states.duplicate(true),"classAvailable":_class_available,
		"shieldOrnament":_stage_ornament,"mountedNodes":_added.size(),"references":_references.size(),
		"baselineTriangles":_baseline,"ownedGeometryTriangles":triangles,"cache":_catalog.inspection(),
		"playing":is_instance_valid(_animation) and _animation.is_playing()}
# Release per-instance tints while the renderer still owns each mesh.
# Never change the imported surfaces shared with other previews.
static func release_preview(root:Node)->void:
	for mesh:MeshInstance3D in root.find_children("*","MeshInstance3D",true,false):
		for i in range(mesh.get_surface_override_material_count()):
			if mesh.get_surface_override_material(i)!=null:
				mesh.set_surface_override_material(i,null)
	root.free()

func _release() -> void:
	if is_instance_valid(_stage): release_preview(_stage)
	_stage=null
	_character=null
	_animation=null
	_added.clear()
	_references.clear()
	_states.clear()
	_stage_ornament=false
	_class_available=false
	_baseline=0
func clear() -> void:
	_release()
	_snapshot.clear()
	_materials.clear()
	_catalog.clear()
