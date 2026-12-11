extends "res://scripts/presentation_v2/rigs/rig_preview.gd"
## Candidate for all seven classes. Pilot paths and implementation remain untouched.
const EXT_ROOT="res://assets/edran_rig_v2_extension/"
const EXT_FILES={"paladín":"paladin","asesino":"asesino","nigromante":"nigromante","monje":"monje"}
const EXT_ALLOWED={"paladín":["maza","hacha"],"asesino":["garras"],"nigromante":["guadana","baculo","varita"],"monje":["nudillos"]}
var _extension:Dictionary={}
var _attached_count:=0
func _ready()->void:
	super._ready()
	var parsed:Variant=JSON.parse_string(FileAccess.get_file_as_string(EXT_ROOT+"manifest.json"))
	if parsed is Dictionary and parsed.get("schema")=="edran-rig-extension-1": _extension=parsed
func configure(raw:Dictionary,lod:int=0)->bool:
	if not EXT_FILES.has(raw.get("classId")): return super.configure(raw,lod)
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
	if not _extension.get("classes",{}).has(next.classId): return _use_fallback("extension_manifest_missing")
	if next.shieldOrnament: return _use_fallback("shield_ornament_not_in_skin")
	if next.equipment.has("arma") and next.equipment.arma.baseId not in EXT_ALLOWED[next.classId]: return _use_fallback("grip_not_verified")
	if next.equipment.has("anillo") or next.equipment.has("amuleto"): return _use_fallback("jewelry_not_in_skin")
	var path:String=EXT_ROOT+EXT_FILES[next.classId]+"_lod"+str(lod)+".gltf"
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
	var row:Dictionary=_extension.classes[next.classId].lods[lod]
	if not is_instance_valid(_skeleton) or _skeleton.get_bone_count()!=int(row.jointCount) or not is_instance_valid(_animation): return _use_fallback("missing_skin_or_clips")
	for slot in ["body","casco","pecho","guantes","botas"]:
		if not _parts.has(slot) or _parts[slot].skin==null: return _use_fallback("missing_skinned_slot")
	for clip in CLIPS:
		if _clip_name(clip).is_empty(): return _use_fallback("missing_clip")
	for slot in SLOTS:
		var mesh:MeshInstance3D=_parts[slot]
		var item:Dictionary=next.equipment.get(slot,{})
		if not item.is_empty():
			_tint(mesh,item.rarity)
			_states[slot]={"mode":"fitted_source_skin","baseId":item.baseId,"rarity":item.rarity}
		else: _states[slot]={"mode":"default_clothing"}
	if next.equipment.has("arma") and not _mount_extension(next.equipment.arma,row.sockets): return _use_fallback("weapon_socket_or_resource_missing")
	_model.rotation.y=-PI/2.0
	if not next.reducedMotion: play_clip("idle")
	return true
func _mount_extension(item:Dictionary,sockets:Array)->bool:
	var expected:=2 if _snapshot.classId in ["asesino","monje"] else 1
	if sockets.size()!=expected: return false
	var found:Array[String]=[]
	for socket in sockets:
		if not socket is String or socket in found: return false
		found.append(socket)
		var index:=_skeleton.find_bone(socket)
		if index<0: index=_skeleton.find_bone(socket.replace("-","_"))
		if index<0: return false
		var pose:=_skeleton.global_transform*_skeleton.get_bone_global_pose(index)
		var axes:=pose.basis.get_scale()
		if not axes.is_finite() or minf(absf(axes.x),minf(absf(axes.y),absf(axes.z)))<0.00001: return false
		var model:=_catalog.instantiate_model(item.baseId,"arma")
		if model==null: return false
		var attachment:=BoneAttachment3D.new()
		attachment.name="PreviewWeaponSocket_"+str(_attached_count)
		_skeleton.add_child(attachment)
		attachment.bone_idx=index
		attachment.add_child(model)
		model.basis=Basis.from_scale(Vector3(1.0/axes.x,1.0/axes.y,1.0/axes.z))*Basis(Vector3.UP,PI/2.0)
		_tint(model,item.rarity)
		if _attached_count==0: _weapon=attachment
		_attached_count+=1
	_states.arma={"mode":"bone_attachment_candidate","baseId":item.baseId,"bones":found}
	return true
func _release()->void:
	super._release()
	_attached_count=0
func inspection()->Dictionary:
	var r:=super.inspection()
	r["weaponAttachments"]=_attached_count if EXT_FILES.has(r.classId) else (1 if r.weaponAttached else 0)
	r["extension"]=EXT_FILES.has(r.classId)
	return r
