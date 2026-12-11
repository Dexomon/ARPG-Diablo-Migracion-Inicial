extends "res://scripts/presentation_v2/character_animation_bridge/animation_bridge.gd"
## Isolated RigExtension view. Extra clips are local copies, no live animation resources edited.
const ROOT="res://assets/edran_character_motion_quality_v2/"
const EXTRA=["turn","recovery","stance"]
var _data:Dictionary={}
var _class:=""
var _quality_lib:AnimationLibrary
var _owner_player:AnimationPlayer
var _turn:Tween
var _yaw:=0.0
func _ready()->void:
	super._ready()
	var d:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if d is Dictionary and d.get("schema")=="edran-character-motion-quality-1":
		for row in d.rows: _data[row.classId]=row
func catalog()->Array:
	return _data.values().duplicate(true)
func _stop_turn()->void:
	if _turn!=null and _turn.is_valid(): _turn.kill()
	_turn=null
func _remove_library()->void:
	if is_instance_valid(_owner_player) and _owner_player.has_animation_library(&"edran_quality"):
		_owner_player.remove_animation_library(&"edran_quality")
	_owner_player=null
	_quality_lib=null
func configure(snapshot:Dictionary,lod:int=0)->bool:
	if not _data.has(snapshot.get("classId")): return false
	if snapshot==_configured_snapshot and lod==_configured_lod: return super.configure(snapshot,lod)
	if not super.configure(snapshot,lod): return false
	_stop_turn()
	_remove_library()
	_class=snapshot.classId
	var player:=_player(_view)
	if player==null: return true # truthful fallback
	var idle:=_name(player,"idle")
	var attack:=_name(player,"attack")
	if idle==&"": return true
	var spec:Dictionary=_data[_class]
	var idle_source:=player.get_animation(idle)
	var lib:=AnimationLibrary.new()
	# Stance and turn retain every track and path of the original owned pose.
	var stance:=idle_source.duplicate(true) as Animation
	stance.length=idle_source.length
	stance.loop_mode=Animation.LOOP_LINEAR
	lib.add_animation(&"stance",stance)
	var turn:=_hold_pose(idle_source,float(spec.turnSeconds),0)
	lib.add_animation(&"turn",turn)
	if attack!=&"":
		var recovery:=_recovery(player.get_animation(attack),idle_source,float(spec.settleSeconds))
		lib.add_animation(&"recovery",recovery)
	if player.add_animation_library(&"edran_quality",lib)==OK:
		_quality_lib=lib
		_owner_player=player
	return true
func _hold_pose(source:Animation,duration:float,index:int)->Animation:
	var a:=Animation.new()
	a.length=duration
	for i in range(source.get_track_count()):
		if source.track_get_key_count(i)==0 or source.track_get_type(i) not in [Animation.TYPE_VALUE,Animation.TYPE_POSITION_3D,Animation.TYPE_ROTATION_3D,Animation.TYPE_SCALE_3D]: continue
		var t:=a.add_track(source.track_get_type(i))
		a.track_set_path(t,source.track_get_path(i))
		var value:Variant=source.track_get_key_value(i,index)
		a.track_insert_key(t,0.0,value)
		a.track_insert_key(t,duration,value)
	return a
func _recovery(attack:Animation,idle:Animation,duration:float)->Animation:
	var a:=Animation.new()
	a.length=duration
	for i in range(idle.get_track_count()):
		if idle.track_get_key_count(i)==0 or idle.track_get_type(i) not in [Animation.TYPE_VALUE,Animation.TYPE_POSITION_3D,Animation.TYPE_ROTATION_3D,Animation.TYPE_SCALE_3D]: continue
		var path:=idle.track_get_path(i)
		var type:=idle.track_get_type(i)
		var t:=a.add_track(type)
		a.track_set_path(t,path)
		var rest:Variant=idle.track_get_key_value(i,0)
		var from:Variant=rest
		var k:=attack.find_track(path,type)
		if k>=0 and attack.track_get_key_count(k)>0: from=attack.track_get_key_value(k,attack.track_get_key_count(k)-1)
		a.track_insert_key(t,0.0,from)
		a.track_insert_key(t,duration,rest)
	return a
func consume(event:Dictionary)->bool:
	var semantic:Variant=event.get("semantic")
	if semantic not in EXTRA:
		var ok:=super.consume(event)
		if ok and semantic in ACTIONS: _stop_turn()
		return ok
	var seq:Variant=event.get("sequence")
	if _profile.is_empty() or event.get("profileId")!=_profile or event.get("revision")!=_revision or event.get("confirmed")!=true or not seq is int or seq<=_sequence: return false
	var angle:Variant=event.get("yaw",_yaw)
	if semantic=="turn" and (not (angle is int or angle is float) or not is_finite(float(angle)) or absf(float(angle))>TAU): return false
	if _reduced:
		_sequence=seq
		_semantic=semantic
		return true
	var player:=_player(_view)
	var name:=StringName("edran_quality/"+str(semantic))
	if player==null or not player.has_animation(name): return _reject("quality_clip_unavailable")
	var spec:Dictionary=_data[_class]
	if semantic!="stance" or _semantic!="stance":
		player.play(name,float(spec.blend[semantic]))
		player.seek(0.0,true)
	if semantic=="turn":
		_stop_turn()
		_yaw=rotation.y+angle_difference(rotation.y,float(angle))
		_turn=create_tween()
		_turn.tween_property(self,"rotation:y",_yaw,float(spec.turnSeconds))
	_sequence=seq
	_semantic=semantic
	_actual=String(name)
	_reason=""
	_stats.accepted+=1
	return true
func inspection()->Dictionary:
	return super.inspection().merged({"classId":_class,"qualityClips":_quality_lib.get_animation_list() if _quality_lib!=null else PackedStringArray(),"yaw":rotation.y,"ownedLibrary":_quality_lib!=null},true)
func clear()->void:
	_stop_turn()
	_remove_library()
	super.clear()
	_class=""
	_yaw=0.0
	rotation.y=0.0
