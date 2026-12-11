extends "res://scripts/presentation_v2/creature_motion/motion_preview.gd"
## Variant amplitudes for owned preview only. Never edits live actors.
const QUALITY_ROOT="res://assets/edran_creature_motion_quality_v2/"
const VARIANTS=["restrained","expressive"]
const SEMANTICS=["idle","walk","attack","anticipate","recovery","defeat"]
var _quality:Dictionary={}
var _original:Dictionary={}
var _variant:=""
var _identity:=""
var _sequence:=-1
var _semantic:=""
func _ready()->void:
	super._ready()
	_original=_manifest.duplicate(true)
	var data:Variant=JSON.parse_string(FileAccess.get_file_as_string(QUALITY_ROOT+"manifest.json"))
	if data is Dictionary and data.get("schema")=="edran-creature-motion-quality-1": _quality=data
func catalog()->Array:
	return _quality.get("rows",[]).duplicate(true)
func _spec(family:String,variant:String)->Dictionary:
	for r in _quality.get("rows",[]):
		if r.family!=family: continue
		for v in r.variants:
			if v.id==variant: return v
	return {}
func configure_quality(creature_id:String,lod:int,variant:String,reduced:bool=false)->bool:
	if not is_node_ready() or lod not in [0,1] or variant not in VARIANTS: return false
	var record:=_registry.lookup(creature_id,lod)
	if record.is_empty() or record.boss: return false
	var spec:=_spec(record.family,variant)
	if spec.is_empty(): return false
	if is_instance_valid(_preview) and _record.get("creatureId")==creature_id and int(_record.get("requestedLod",-1))==lod and _variant==variant and _reduced==reduced: return true
	clear()
	_manifest=_original.duplicate(true)
	# Only cosmetic amplitudes on the already-authored anatomy; keep attack timing/keys intact.
	for key in _manifest.get("profiles",{}):
		var p:Dictionary=_manifest.profiles[key]
		if p.family!=record.family: continue
		for clip in ["idle","walk"]:
			var gain:float=spec.idleGain if clip=="idle" else spec.walkGain
			for track in p.clips[clip].tracks:
				for k in track["keys"]: k[1]=float(k[1])*gain
	if not super.configure(creature_id,lod,reduced): return false
	_variant=variant
	if is_instance_valid(_player) and _mode=="anatomical_candidate":
		_add_recovery(float(spec.recoveryGain))
	return true
func _add_recovery(gain:float)->void:
	var attack:Animation=_player.get_animation("attack")
	if attack==null: return
	var recovery:=Animation.new()
	recovery.length=.35
	recovery.loop_mode=Animation.LOOP_NONE
	for i in range(attack.get_track_count()):
		var track:=recovery.add_track(Animation.TYPE_VALUE)
		recovery.track_set_path(track,attack.track_get_path(i))
		var rest:Variant=attack.track_get_key_value(i,0)
		var peak:Variant=attack.track_get_key_value(i,maxi(0,attack.track_get_key_count(i)-2))
		var final:Variant=attack.track_get_key_value(i,attack.track_get_key_count(i)-1)
		var settle:Variant=final
		if rest is Quaternion and peak is Quaternion: settle=rest.slerp(peak,gain)
		elif rest is Vector3 and peak is Vector3: settle=rest.lerp(peak,gain)
		recovery.track_insert_key(track,0.0,final)
		recovery.track_insert_key(track,.12,settle)
		recovery.track_insert_key(track,.35,rest)
	_player.get_animation_library(&"").add_animation(&"recovery",recovery)
func consume(event:Dictionary)->bool:
	var id:Variant=event.get("id")
	var sequence:Variant=event.get("sequence")
	var semantic:Variant=event.get("semantic")
	if not is_instance_valid(_preview) or event.get("confirmed")!=true or not id is String or id.is_empty() or id.length()>128 or event.get("creatureId")!=_record.get("creatureId") or not sequence is int or sequence<=_sequence or semantic not in SEMANTICS: return false
	if not _identity.is_empty() and id!=_identity: return false
	if _reduced:
		_identity=id
		_sequence=sequence
		_semantic=semantic
		return true
	if semantic==_semantic and semantic in ["idle","walk"]:
		_sequence=sequence
		return true
	var ok:=false
	if semantic=="recovery":
		if is_instance_valid(_player) and _player.has_animation("recovery"):
			_player.play("recovery",.06)
			ok=true
		else:
			# Missing recovery art does not fabricate an attack.
			ok=play_clip("idle")
	else:
		ok=play_clip(semantic)
	if not ok: return false
	if is_instance_valid(_player) and semantic not in ["idle","walk"]: _player.seek(0.0,true)
	_identity=id
	_sequence=sequence
	_semantic=semantic
	return true
func inspection()->Dictionary:
	return super.inspection().merged({"variant":_variant,"semantic":_semantic,"identity":_identity,"sequence":_sequence,"recoveryAvailable":is_instance_valid(_player) and _player.has_animation("recovery")},true)
func clear()->void:
	super.clear()
	_variant=""
	_identity=""
	_sequence=-1
	_semantic=""
