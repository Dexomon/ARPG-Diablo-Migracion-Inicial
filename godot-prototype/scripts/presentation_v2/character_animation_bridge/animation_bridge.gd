extends Node3D
## Owned character preview only. Never drives a live Player or combat clock.
const Rig=preload("res://scripts/presentation_v2/rig_extension/rig_extension_view.gd")
const LOCOMOTION=["idle","walk","run"]
const ACTIONS=["attack","dodge","defeat"]
const ALL=["idle","walk","run","attack","dodge","defeat"]
const BLENDS={"idle":.16,"walk":.14,"run":.12,"attack":.06,"dodge":.06,"defeat":.10}
var _view:Rig
var _profile:=""
var _revision:=-1
var _configured_snapshot:Dictionary={}
var _configured_lod:=-1
var _sequence:=-1
var _reduced:=false
var _semantic:=""
var _actual:=""
var _reason:=""
var _stats:={"accepted":0,"rejected":0,"unchanged":0,"replayed":0,"fallbacks":0}
func _ready()->void:
	_view=Rig.new()
	add_child(_view)
func _player(node:Node)->AnimationPlayer:
	if node is AnimationPlayer: return node
	for child in node.get_children():
		var found:=_player(child)
		if found!=null: return found
	return null
func _name(player:AnimationPlayer,semantic:String)->StringName:
	if player==null: return &""
	for n in player.get_animation_list():
		var s:=String(n)
		if s==semantic or s.ends_with("/"+semantic) or s.ends_with("_"+semantic): return n
	return &""
func _reject(reason:String)->bool:
	_reason=reason
	_stats.rejected+=1
	return false
func configure(snapshot:Dictionary,lod:int=0)->bool:
	if not is_instance_valid(_view): return _reject("not_ready")
	var profile:Variant=snapshot.get("profileId")
	var rev:Variant=snapshot.get("revision")
	var reduced:Variant=snapshot.get("reducedMotion",false)
	if not profile is String or profile.is_empty() or not rev is int or rev<0 or not reduced is bool: return _reject("identity")
	var same:=profile==_profile
	if same and rev<_revision: return _reject("revision")
	if same and snapshot==_configured_snapshot and lod==_configured_lod: return true
	var old_player:=_player(_view)
	var old_semantic:=_semantic
	var phase:=0.0
	if same and old_semantic in LOCOMOTION and is_instance_valid(old_player) and old_player.is_playing() and old_player.current_animation_length>0:
		phase=clampf(old_player.current_animation_position/old_player.current_animation_length,0,1)
	if not _view.configure(snapshot,lod): return _reject("rig_configure")
	_configured_snapshot=snapshot.duplicate(true)
	_configured_lod=lod
	if not same: _sequence=-1
	_profile=profile
	_revision=rev
	_reduced=reduced
	_semantic=""
	_actual=""
	_reason=""
	if _reduced:
		var player:=_player(_view)
		if is_instance_valid(player): player.pause()
		_reason="reduced_motion"
		return true
	# Only locomotion survives a rebuild. No invented replay of an attack/dodge/defeat.
	# Defeat is re-applied only by caller's confirmed state after a rebuild.
	var next:=old_semantic if same and old_semantic in LOCOMOTION else "idle"
	_play(next,0.0)
	var current:=_player(_view)
	if same and current!=null and current.is_playing() and next in LOCOMOTION:
		current.seek(current.current_animation_length*phase,true)
	return true
func _play(semantic:String,blend:float,restart:bool=false)->bool:
	var player:=_player(_view)
	var target:=_name(player,semantic)
	var actual:=semantic
	if target==&"" and semantic=="run":
		target=_name(player,"walk")
		actual="walk"
	if target==&"":
		_reason="clip_unavailable:"+semantic
		return false
	player.play(target,blend,1.0)
	if restart: player.seek(0.0,true)
	_semantic=semantic
	_actual=actual
	_reason="" if actual==semantic else "run_fallback_walk"
	if actual!=semantic: _stats.fallbacks+=1
	return true
func consume(event:Dictionary)->bool:
	var id:Variant=event.get("profileId")
	var rev:Variant=event.get("revision")
	var seq:Variant=event.get("sequence")
	var semantic:Variant=event.get("semantic")
	var confirmed:Variant=event.get("confirmed",false)
	if _profile.is_empty() or id!=_profile or not rev is int or rev!=_revision or not seq is int or seq<0 or not semantic is String or semantic not in ALL or not confirmed is bool or not confirmed: return _reject("unconfirmed_or_stale")
	if seq<=_sequence: return _reject("sequence")
	_sequence=seq
	if _reduced:
		_reason="reduced_motion"
		return true
	if semantic==_semantic and semantic in LOCOMOTION:
		_stats.unchanged+=1
		return true
	var restart:bool=semantic==_semantic and semantic in ACTIONS
	if not _play(semantic,float(BLENDS[semantic]),restart): return _reject(_reason)
	if restart: _stats.replayed+=1
	_stats.accepted+=1
	return true
func inspection()->Dictionary:
	return {"profileId":_profile,"revision":_revision,"sequence":_sequence,"semantic":_semantic,"actualClip":_actual,"reason":_reason,"reducedMotion":_reduced,"view":_view.inspection() if is_instance_valid(_view) else {},"stats":_stats.duplicate()}
func clear()->void:
	if is_instance_valid(_view): _view.clear()
	_profile=""
	_revision=-1
	_configured_snapshot.clear()
	_configured_lod=-1
	_sequence=-1
	_semantic=""
	_actual=""
	_reason=""
	_reduced=false
