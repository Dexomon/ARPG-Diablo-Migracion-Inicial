extends Node3D
## Isolated pilot. Uses a real imported skin if available, otherwise 020D.
const Old=preload("res://scripts/presentation_v2/equipment/class_equipment_view.gd")
const Catalog=preload("res://scripts/equipment_presentation/catalog.gd")
const ClassCatalog=preload("res://scripts/class_presentation/catalog.gd")
const ROOT:="res://assets/edran_rig_v2/"
const SLOTS:=["casco","pecho","guantes","botas"]
const CLIPS:=["idle","walk","run","attack","dodge","defeat"]
const ALLOWED:={"guerrero":["mandoble","martillo","hacha"],"cazador":["arco"],"arcanista":["baculo","guadana","varita"]}
var _manifest:Dictionary={}
var _catalog:=Catalog.new()
var _model:Node3D
var _fallback:Old
var _skeleton:Skeleton3D
var _animation:AnimationPlayer
var _weapon:BoneAttachment3D
var _parts:Dictionary={}
var _snapshot:Dictionary={}
var _lod:=0
var _reason:=""
var _states:Dictionary={}
func _ready()->void:
	var parsed:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if parsed is Dictionary and parsed.get("schema")=="edran-rig-pilot-1": _manifest=parsed

func _validate(raw:Dictionary)->Dictionary:
	if not raw.get("profileId") is String or raw.profileId.is_empty() or raw.profileId.length()>128 or not raw.get("revision") is int or raw.revision<0: return {}
	if not raw.get("classId") is String or ClassCatalog.describe(raw.classId).is_empty() or not raw.get("equipment") is Dictionary: return {}
	if not raw.get("reducedMotion",false) is bool or not raw.get("shieldOrnament",false) is bool: return {}
	if raw.get("shieldOrnament",false) and raw.classId!="paladín": return {}
	var equipment:Dictionary={}
	for slot in raw.equipment:
		var item:Variant=raw.equipment[slot]
		if slot not in Old.SLOTS or not item is Dictionary or not item.get("baseId") is String or not item.get("rarity") is String or not Old.COLORS.has(item.rarity): return {}
		var row:=Catalog.describe(item.baseId,slot)
		if row.is_empty() or raw.classId not in row.classes: return {}
		equipment[slot]={"baseId":item.baseId,"rarity":item.rarity}
	return {"profileId":raw.profileId,"revision":raw.revision,"classId":raw.classId,"equipment":equipment,
		"reducedMotion":raw.get("reducedMotion",false),"shieldOrnament":raw.get("shieldOrnament",false)}

func configure(raw:Dictionary,lod:int=0)->bool:
	if not is_node_ready() or lod not in [0,1]: return false
	var next:=_validate(raw)
	if next.is_empty(): return false
	if next.profileId==_snapshot.get("profileId"):
		if next.revision<int(_snapshot.revision): return false
		if next.revision==_snapshot.revision and next!=_snapshot: return false
	if next==_snapshot and lod==_lod and (is_instance_valid(_model) or is_instance_valid(_fallback)): return true
	_release()
	_snapshot=next
	_lod=lod
	if not ALLOWED.has(next.classId): return _use_fallback("class_not_in_pilot")
	if not _manifest.get("classes",{}).has(next.classId): return _use_fallback("manifest_missing")
	if next.equipment.has("arma") and next.equipment.arma.baseId not in ALLOWED[next.classId]: return _use_fallback("grip_not_verified")
	if next.equipment.has("anillo") or next.equipment.has("amuleto"):
		# Pilot does not yet supply fitted jewelry. Keep the current complete reference view.
		return _use_fallback("jewelry_not_in_pilot")
	var path: String = ROOT+next.classId+"_lod"+str(lod)+".gltf"
	if not ResourceLoader.exists(path,"PackedScene"): return _use_fallback("rig_not_imported")
	var packed:=load(path) as PackedScene
	if packed==null: return _use_fallback("rig_load_failed")
	var instance:=packed.instantiate()
	if not instance is Node3D:
		instance.free()
		return _use_fallback("wrong_root")
	_model=instance
	add_child(_model)
	_collect(_model)
	if not is_instance_valid(_skeleton) or _skeleton.get_bone_count()<16 or not is_instance_valid(_animation): return _use_fallback("missing_skin_or_clips")
	for slot in ["body","casco","pecho","guantes","botas"]:
		if not _parts.has(slot) or _parts[slot].skin==null: return _use_fallback("missing_skinned_slot")
	for clip in CLIPS:
		if _clip_name(clip).is_empty(): return _use_fallback("missing_clip")
	for slot in SLOTS:
		var mesh:MeshInstance3D=_parts[slot]
		var item:Dictionary=next.equipment.get(slot,{})
		# Fitted modular surface, retain default clothing when no item is supplied.
		if not item.is_empty():
			_tint(mesh,item.rarity)
			_states[slot]={"mode":"fitted_source_skin","baseId":item.baseId,"rarity":item.rarity}
		else: _states[slot]={"mode":"default_clothing"}
	if next.equipment.has("arma") and not _mount(next.equipment.arma): return _use_fallback("weapon_socket_or_resource_missing")
	_model.rotation.y=-PI/2.0
	if not next.reducedMotion: play_clip("idle")
	return true

func _collect(node:Node)->void:
	if node is Skeleton3D: _skeleton=node
	if node is AnimationPlayer: _animation=node
	if node is MeshInstance3D and String(node.name).begins_with("RigMesh_"):
		_parts[String(node.name).trim_prefix("RigMesh_")]=node
	for child in node.get_children(): _collect(child)
func _clip_name(semantic:String)->String:
	if not is_instance_valid(_animation): return ""
	for name in _animation.get_animation_list():
		var text:=String(name)
		if text==semantic or text.ends_with("/"+semantic) or text.ends_with("_"+semantic): return text
	return ""
func _tint(node:Node,rarity:String)->void:
	if node is MeshInstance3D and node.mesh!=null:
		for i in range(node.mesh.get_surface_count()):
			var old: Material = node.get_active_material(i)
			if old is StandardMaterial3D:
				var mat:=old.duplicate() as StandardMaterial3D
				mat.albedo_color=mat.albedo_color.lerp(Color(Old.COLORS[rarity]),0.28)
				node.set_surface_override_material(i,mat)
	for child in node.get_children(): _tint(child,rarity)
func _mount(item:Dictionary)->bool:
	var socket:String=_manifest.classes[_snapshot.classId].lods[_lod].sockets[0]
	var index:=_skeleton.find_bone(socket)
	if index<0: index=_skeleton.find_bone(socket.replace("-","_"))
	if index<0: return false
	var model:=_catalog.instantiate_model(item.baseId,"arma")
	if model==null: return false
	var pose:=_skeleton.global_transform*_skeleton.get_bone_global_pose(index)
	var axes:=pose.basis.get_scale()
	if not axes.is_finite() or minf(absf(axes.x),minf(absf(axes.y),absf(axes.z)))<0.00001:
		model.free()
		return false
	_weapon=BoneAttachment3D.new()
	_weapon.name="PreviewWeaponSocket"
	_skeleton.add_child(_weapon)
	_weapon.bone_idx=index
	_weapon.add_child(model)
	model.basis=Basis.from_scale(Vector3(1.0/axes.x,1.0/axes.y,1.0/axes.z))*Basis(Vector3.UP,PI/2.0)
	_tint(model,item.rarity)
	_states.arma={"mode":"bone_attachment_candidate","baseId":item.baseId,"bone":socket}
	return true
func _use_fallback(reason:String)->bool:
	_release()
	_reason=reason
	_fallback=Old.new()
	add_child(_fallback)
	return _fallback.configure(_snapshot)
func play_clip(semantic:String)->bool:
	if semantic not in CLIPS or _snapshot.get("reducedMotion",false): return false
	if is_instance_valid(_fallback): return _fallback.play_clip(semantic)
	var name:=_clip_name(semantic)
	if name.is_empty(): return false
	_animation.play(name)
	return true
func inspection()->Dictionary:
	return {"mode":"fallback_020d" if is_instance_valid(_fallback) else ("skin_candidate" if is_instance_valid(_model) else "empty"),
		"reason":_reason,"classId":_snapshot.get("classId",""),"lod":_lod,"boneCount":_skeleton.get_bone_count() if is_instance_valid(_skeleton) else 0,
		"parts":_parts.keys(),"states":_states.duplicate(true),"weaponAttached":is_instance_valid(_weapon),"children":get_child_count()}
func _release()->void:
	if is_instance_valid(_model): Old.release_preview(_model)
	if is_instance_valid(_fallback):
		_fallback.clear()
		_fallback.free()
	_model=null
	_fallback=null
	_skeleton=null
	_animation=null
	_weapon=null
	_parts.clear()
	_states.clear()
	_reason=""
func clear()->void:
	_release()
	_snapshot.clear()
	_catalog.clear()
