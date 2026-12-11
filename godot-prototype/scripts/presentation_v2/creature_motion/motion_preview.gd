extends Node3D
## New clips are constructed only on an owned presentation copy.
const Registry=preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
const ROOT:="res://assets/edran_creature_motion_v2/"
const CLIPS:=["idle","walk","attack","anticipate","defeat"]
var _registry:=Registry.new()
var _manifest:Dictionary={}
var _preview:Node3D
var _source:AnimationPlayer
var _player:AnimationPlayer
var _record:Dictionary={}
var _mode:="empty"
var _reason:=""
var _reduced:=false
var _nodes:Dictionary={}
var _rest:Dictionary={}
func _ready()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-creature-motion-1": _manifest=raw
func configure(creature_id:String,lod:int=0,reduced_motion:bool=false)->bool:
	if not is_node_ready() or _registry.lookup(creature_id,lod).is_empty(): return false
	if is_instance_valid(_preview) and _record.get("creatureId")==creature_id and int(_record.get("requestedLod",-1))==lod and _reduced==reduced_motion: return true
	clear()
	_reduced=reduced_motion
	_preview=_registry.build_preview(creature_id,lod)
	if _preview==null: return false
	add_child(_preview)
	_record=_preview.get_meta("presentation",{}).duplicate(true)
	_record["requestedLod"]=lod
	_source=Registry.animation_player(_preview)
	if is_instance_valid(_source): _source.stop()
	if _preview.get_meta("fallback",true):
		_mode="placeholder"
		_reason="source_missing"
		return true
	var profile:Dictionary=_manifest.get("profiles",{}).get(_record.get("modelKey"),{})
	if profile.is_empty(): return _fallback("profile_unavailable")
	for name in profile.requiredNodes:
		var nodes:Array[Node3D]=[]
		_find(_preview,name,nodes)
		if nodes.size()!=1: return _fallback("anchor_missing_or_ambiguous:"+name)
		_nodes[name]=nodes[0]
		_rest[name]={"position":nodes[0].position,"quaternion":nodes[0].quaternion,"scale":nodes[0].scale}
	var lib:=AnimationLibrary.new()
	var properties:Dictionary={}
	for semantic in CLIPS:
		for track in profile.clips[semantic].tracks:
			properties[track.node+"|"+track.mode]={"node":track.node,"mode":track.mode}
	for semantic in CLIPS:
		var spec:Dictionary=profile.clips[semantic]
		var animation:=Animation.new()
		animation.length=float(spec.duration)
		animation.loop_mode=Animation.LOOP_LINEAR if spec.loop else Animation.LOOP_NONE
		var selected:Dictionary={}
		for row in spec.tracks: selected[row.node+"|"+row.mode]=row
		for key in properties:
			var data:Dictionary=properties[key]
			var row:Dictionary=selected.get(key,{})
			var target:Node3D=_nodes[data.node]
			var rest:Dictionary=_rest[data.node]
			var property:="quaternion" if data.mode=="rotation" else ("scale" if data.mode=="squash" else "position")
			var index:=animation.add_track(Animation.TYPE_VALUE)
			animation.track_set_path(index,NodePath(String(_preview.get_path_to(target))+":"+property))
			animation.track_set_interpolation_type(index,Animation.INTERPOLATION_LINEAR)
			var keys:Array=row.get("keys",[[0.0,0.0],[1.0,0.0]])
			var axis:=_axis(row.get("axis","y"))
			for k in keys:
				var amount:=float(k[1])
				var value:Variant
				if data.mode=="rotation": value=rest.quaternion*Quaternion(axis,amount)
				elif data.mode=="position": value=rest.position+axis*amount
				else: value=rest.scale*Vector3(1.0-0.4*amount,1.0+amount,1.0-0.4*amount)
				animation.track_insert_key(index,float(k[0])*animation.length,value)
		if lib.add_animation(semantic,animation)!=OK: return _fallback("animation_library")
	_player=AnimationPlayer.new()
	_player.name="D_MotionPreview"
	_preview.add_child(_player)
	_player.root_node=NodePath("..")
	if _player.add_animation_library(&"",lib)!=OK: return _fallback("animation_library")
	_mode="anatomical_candidate"
	if not _reduced: play_clip("idle")
	return true
func _axis(value:String)->Vector3:
	match value:
		"x": return Vector3.RIGHT
		"z": return Vector3.BACK
		_: return Vector3.UP
func _find(node:Node,needle:String,result:Array[Node3D])->void:
	if node is Node3D and (String(node.name)==needle or String(node.name)==needle.replace("-","_")): result.append(node)
	for child in node.get_children(): _find(child,needle,result)
func _fallback(reason:String)->bool:
	if is_instance_valid(_player): _player.free()
	_player=null
	_nodes.clear()
	_rest.clear()
	_mode="original_clips"
	_reason=reason
	if not _reduced and is_instance_valid(_source): Registry.play_preview(_preview,"idle")
	return true
func play_clip(semantic:String)->bool:
	if _reduced or semantic not in CLIPS or not is_instance_valid(_preview): return false
	if is_instance_valid(_player):
		if not _player.has_animation(semantic): return false
		_player.play(semantic)
		return true
	return Registry.play_preview(_preview,semantic)
func seek_fraction(fraction:float)->bool:
	# Presentation clock may be mapped by A to an actual confirmed warning.
	if not is_instance_valid(_player) or not _player.is_playing() or not is_finite(fraction) or fraction<0.0 or fraction>1.0: return false
	_player.seek(_player.current_animation_length*fraction,true)
	return true
func inspection()->Dictionary:
	return {"mode":_mode,"reason":_reason,"record":_record.duplicate(true),"anchors":_nodes.size(),"clipCount":_player.get_animation_list().size() if is_instance_valid(_player) else 0,
		"reducedMotion":_reduced,"children":get_child_count(),"particles":0,"lights":0}
func clear()->void:
	if is_instance_valid(_preview): _preview.free()
	_preview=null
	_source=null
	_player=null
	_nodes.clear()
	_rest.clear()
	_record.clear()
	_mode="empty"
	_reason=""
