extends Node3D
## Owned character copy & optional rigid mounting. Never takes a gameplay Node.
const Catalog=preload("res://scripts/equipment_presentation/catalog.gd")
const ClassCatalog=preload("res://scripts/class_presentation/catalog.gd")
const Geometry=preload("res://scripts/equipment_presentation/geometry.gd")
const SLOTS := ["arma","casco","pecho","guantes","botas","anillo","amuleto"]
# Exact path components audited in actual imported original collection only.
const ANCHORS:Dictionary={
	"guerrero":[["handR","weapon-mandoble"]],
	"cazador":[["handL","weapon-arco"]],
	"arcanista":[["handR","weapon-baculo"]],
	"paladín":[["handR","weapon-maza"]],
	"asesino":[["handR","weapon-garras"],["handL","weapon-garras2"]],
	"nigromante":[["handR","weapon-guadana"]],
	"monje":[["handR","weapon-nudillos"],["handL","weapon-nudillos2"]]
}
# No inferred socket when an incompatible grip has no exact existing anchor.
const MOUNTABLE:Dictionary={
	"guerrero":["mandoble","martillo","hacha"],"cazador":["arco"],
	"arcanista":["baculo","guadana","varita"],"paladín":["maza","hacha"],
	"asesino":["garras"],"nigromante":["guadana","baculo","varita"],"monje":["nudillos"]
}
var _catalog:=Catalog.new()
var _character:Node3D
var _animation:AnimationPlayer
var _idle:=""
var _class_id:=""
var _revision:=-1
var _equipment:Dictionary={}
var _states:Dictionary={}
var _mounted:Array[Node3D]=[]
var _original:Dictionary={}
var _reduced:=false
var _reference:Node3D
var _displayed_slot:=""
var _reference_base:=""

func configure(snapshot:Dictionary) -> bool:
	# Revision is display-provider revision, no claim that data is authorized.
	if not snapshot.get("revision") is int or snapshot.revision<0 or snapshot.revision<_revision: return false
	if not ClassCatalog.Classes.valid(snapshot.get("classId")) or not snapshot.get("equipment") is Dictionary: return false
	if snapshot.has("reducedMotion") and not snapshot.reducedMotion is bool: return false
	var incoming:Dictionary=snapshot.equipment
	if incoming.size()>SLOTS.size(): return false
	for slot in incoming:
		if not slot is String or slot not in SLOTS or not incoming[slot] is String: return false
		var data:=Catalog.describe(incoming[slot],slot)
		if data.is_empty() or snapshot.classId not in data.classes: return false
	if not is_inside_tree(): return false
	var same:bool=_class_id==snapshot.classId and _equipment==incoming
	_reduced=snapshot.get("reducedMotion",false)
	_revision=snapshot.revision
	if same and is_instance_valid(_character):
		_apply_motion()
		return true
	if _class_id!=snapshot.classId or not is_instance_valid(_character):
		_release_character()
		_class_id=snapshot.classId
		_load_character()
	else: _clear_mounted()
	_equipment=incoming.duplicate(true)
	_refresh_slots()
	_apply_motion()
	return true

func _load_character() -> void:
	var row:=ClassCatalog.describe(_class_id)
	var asset:String=row.referenceModelPath
	if not ResourceLoader.exists(asset): return
	var packed:=load(asset) as PackedScene
	if packed==null: return
	var node:=packed.instantiate()
	if not node is Node3D:
		node.free()
		return
	_character=node
	add_child(_character)
	_character.rotation_degrees.y=-90
	var data:=Geometry.meshes(_character,_character)
	if not data.has:
		_release_character()
		return
	# Normalize original rigid collection scale only for display; retain natural
	# model proportions, no fitting illusion. Root origin from actual AABB.
	var box:AABB=data.bounds
	var fac:=2.05/maxf(.1,box.size.y)
	_character.scale=Vector3.ONE*fac
	_character.position=Vector3(0,-box.position.y*fac,0)
	_animation=_find_animation(_character)
	if _animation!=null:
		for clip in _animation.get_animation_list():
			if String(clip).ends_with("_idle") or String(clip)=="idle" or String(clip).ends_with("/idle"):
				_idle=String(clip)
				break
		if not _idle.is_empty():
			_animation.animation_finished.connect(_replay)
			_animation.play(_idle)

func _find_animation(node:Node) -> AnimationPlayer:
	if node is AnimationPlayer: return node
	for child in node.get_children():
		var found:=_find_animation(child)
		if found!=null: return found
	return null

func _apply_motion() -> void:
	if not is_instance_valid(_animation) or _idle.is_empty(): return
	if _reduced: _animation.pause()
	elif not _animation.is_playing(): _animation.play(_idle)

func _replay(ended:StringName) -> void:
	if not _reduced and is_instance_valid(_animation) and String(ended)==_idle: _animation.play(_idle)

func _find_exact(node:Node,needle:String) -> Array[Node3D]:
	var matches:Array[Node3D]=[]
	if node is Node3D and String(node.name)==needle: matches.append(node)
	for child in node.get_children(): matches.append_array(_find_exact(child,needle))
	return matches

func _anchors() -> Array[Node3D]:
	var result:Array[Node3D]=[]
	if not is_instance_valid(_character): return result
	for pair in ANCHORS.get(_class_id,[]):
		var hands:=_find_exact(_character,pair[0])
		if hands.size()!=1: return []
		var candidates:Array[Node3D]=[]
		for child in hands[0].get_children():
			if child is Node3D and String(child.name)==pair[1]: candidates.append(child)
		if candidates.size()!=1: return []
		result.append(candidates[0])
	return result

func _hide_original(anchors:Array[Node3D]) -> void:
	# Copy only; preserve original visibility of embedded weapon mesh branches.
	for anchor in anchors:
		for child in anchor.get_children():
			if child is Node3D:
				_original[child]=child.visible
				child.hide()

func _restore_original() -> void:
	for child in _original:
		if is_instance_valid(child): child.visible=_original[child]
	_original.clear()

func _clear_mounted() -> void:
	for node in _mounted:
		if is_instance_valid(node): node.free()
	_mounted.clear()
	_restore_original()

func _mount(base_id:String,anchors:Array[Node3D]) -> bool:
	if anchors.is_empty() or base_id not in MOUNTABLE.get(_class_id,[]): return false
	var new_nodes:Array[Node3D]=[]
	# Preflight all instances before hiding anything, even the paired case.
	for anchor in anchors:
		var inherited:=anchor.global_basis.get_scale()
		if not inherited.is_finite() or minf(absf(inherited.x),minf(absf(inherited.y),absf(inherited.z)))<.000001:
			for staged in new_nodes: staged.free()
			return false
		var node:=_catalog.instantiate_model(base_id,"arma")
		if node==null:
			for staged in new_nodes: staged.free()
			return false
		new_nodes.append(node)
	_hide_original(anchors)
	for i in anchors.size():
		var anchor:Node3D=anchors[i]
		var item:Node3D=new_nodes[i]
		item.name="D_EquipmentPreview"
		anchor.add_child(item)
		# Existing class source scale is 1/16. Cancel local inherited nonuniform
		# scale in world visual space, not in gameplay or collider. Keep anchor
		# rotation, convert new +Z front to collection +X front. Avoid fake skin.
		var inverse_scale:=anchor.global_basis.get_scale()
		var scale:float=_character.scale.x
		var factor:=Vector3(scale/inverse_scale.x,scale/inverse_scale.y,scale/inverse_scale.z)
		item.basis=Basis.from_scale(factor)*Basis(Vector3.UP,PI/2.0)
		item.position=Vector3.ZERO
		_mounted.append(item)
	return true

func _refresh_slots() -> void:
	_states.clear()
	var anchors:=_anchors()
	# Empty armor slot never removes baked geometry. Empty weapon hides old
	# embedded weapon only if all known pivots exist in this isolated copy.
	if not _equipment.has("arma") and not anchors.is_empty(): _hide_original(anchors)
	for slot in SLOTS:
		if not _equipment.has(slot): continue
		var base_id:String=_equipment[slot]
		var resolved:=_catalog.resolve(base_id,slot)
		var mode:="reference"
		var reason:="rig_requires_skinned_fit"
		if not resolved.available:
			mode="unavailable"
			reason=resolved.reason
		elif slot=="arma":
			if not is_instance_valid(_character): reason="missing_character"
			elif anchors.is_empty(): reason="missing_verified_anchor"
			elif base_id not in MOUNTABLE.get(_class_id,[]): reason="grip_not_verified"
			elif _mount(base_id,anchors):
				mode="mounted_rigid_preview"
				reason=""
			else: reason="mount_failed"
		# For fallback of a requested weapon, explicitly retain class silhouette,
		# but hide embedded weapon when known so it is not confused with request.
		if slot=="arma" and mode!="mounted_rigid_preview" and not anchors.is_empty(): _hide_original(anchors)
		_states[slot]={"baseId":base_id,"slot":slot,"mode":mode,"reason":reason,"name":resolved.name}
	if not _displayed_slot.is_empty(): show_reference(_displayed_slot)

func show_reference(slot:String) -> bool:
	if slot not in SLOTS: return false
	if is_instance_valid(_reference): _reference.free()
	_reference=null
	_reference_base=""
	_displayed_slot=slot
	if not _equipment.has(slot): return false
	var base_id:String=_equipment[slot]
	var node:=_catalog.instantiate_model(base_id,slot)
	if node==null: return false
	_reference=node
	add_child(node)
	var box:AABB=Geometry.meshes(node,node).bounds
	var scale:=1.0/maxf(.02,maxf(box.size.x,maxf(box.size.y,box.size.z)))
	node.scale=Vector3.ONE*scale
	node.rotation_degrees.y=12
	node.position=Vector3(1.65,.72,0)-node.basis*box.get_center()
	_reference_base=base_id
	return true

func rotate_character(degrees:float) -> bool:
	if not is_instance_valid(_character) or not is_finite(degrees): return false
	_character.rotation_degrees.y=fposmod(_character.rotation_degrees.y+degrees,360.0)
	return true

func _release_character() -> void:
	_clear_mounted()
	if is_instance_valid(_character): _character.free()
	_character=null
	_animation=null
	_idle=""

func clear() -> void:
	_release_character()
	if is_instance_valid(_reference): _reference.free()
	_reference=null
	_class_id=""
	_revision=-1
	_reference_base=""
	_displayed_slot=""
	_equipment.clear()
	_states.clear()
	_catalog.clear()

func inspection() -> Dictionary:
	var mounts:Array=[]
	for node in _mounted:
		if not is_instance_valid(node): continue
		mounts.append({"parent":String(node.get_parent().name),"position":node.position,"globalPosition":node.global_position,"anchorPosition":node.get_parent().global_position,"triangles":Geometry.meshes(node,node).triangles})
	return {"revision":_revision,"classId":_class_id,"equipment":_equipment.duplicate(true),"states":_states.duplicate(true),"anchors":_anchors().size(),"mounted":mounts,"characterAvailable":is_instance_valid(_character),"idle":_idle,"playing":is_instance_valid(_animation) and _animation.is_playing(),"reducedMotion":_reduced,"referenceBaseId":_reference_base,"referenceAvailable":is_instance_valid(_reference),"cache":_catalog.inspection(),"hiddenEmbeddedBranches":_original.size()}
