extends Node3D
## Isolated preview; imported mesh/material resources shared read-only.
const Registry=preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
var _registry:=Registry.new()
var _view:Node3D
var _id:=""
var _creature:=""
var _lod:=-1
var _semantic:=""
var _reason:=""
func apply(row:Dictionary)->bool:
	var id:Variant=row.get("id")
	var creature:Variant=row.get("creatureId")
	var lod:Variant=row.get("lod")
	var semantic:Variant=row.get("semantic")
	var animate:Variant=row.get("animateLocomotion")
	if not id is String or id.is_empty() or not creature is String or not lod is int or lod not in [0,1] or semantic not in ["idle","walk","attack","anticipate","defeat"] or not animate is bool: return false
	if not _id.is_empty() and (_id!=id or _creature!=creature): return false
	var rebuild:=not is_instance_valid(_view) or _lod!=lod
	var phase:=0.0
	var old_player:=Registry.animation_player(_view) if is_instance_valid(_view) else null
	if rebuild and old_player!=null and _semantic==semantic and semantic in ["idle","walk"] and old_player.current_animation_length>0:
		phase=clampf(old_player.current_animation_position/old_player.current_animation_length,0,1)
	if rebuild:
		var candidate:=_registry.build_preview(creature,lod)
		if candidate==null: return false
		if is_instance_valid(_view): _view.free()
		_view=candidate
		add_child(_view)
		_id=id
		_creature=creature
		_lod=lod
		_semantic=""
	var player:=Registry.animation_player(_view)
	var clip:=Registry.clip_name(player,semantic)
	_reason=""
	# No replacement attack animation or warning geometry if absent.
	if clip==&"":
		_reason="missing_clip_or_placeholder:"+str(semantic)
		if player!=null: player.pause()
		_semantic=semantic
		return true
	if rebuild or _semantic!=semantic:
		player.play(clip,.10)
		if rebuild and semantic in ["idle","walk"]:
			player.seek(player.current_animation_length*phase,true)
	_semantic=semantic
	if semantic in ["idle","walk"]:
		if not animate: player.pause()
		elif not player.is_playing(): player.play(clip)
	return true
func inspection()->Dictionary:
	return {"id":_id,"creatureId":_creature,"requestedLod":_lod,"reason":_reason,"presentation":_view.get_meta("presentation",{}).duplicate(true) if is_instance_valid(_view) else {}}
func clear()->void:
	if is_instance_valid(_view): _view.free()
	_view=null
	_id=""
	_creature=""
	_lod=-1
	_semantic=""
	_reason=""
