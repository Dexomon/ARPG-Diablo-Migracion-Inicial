extends "res://scripts/audio_feedback/combat_audio.gd"
## Compatible Audio API; prewarm resources and both voice types once.
const VOICE_CAP:=16
var _free_2d:Array[AudioStreamPlayer]=[]
var _free_3d:Array[AudioStreamPlayer3D]=[]
var _warm:=false
var _lease:=0
var _reused:=0
func _ready()->void:
	simulate_playback=simulate_playback or DisplayServer.get_name()=="headless"
	for kind in KINDS:
		for cue in KINDS[kind]:
			if _cache.has(cue): continue
			var path:String=ROOT+cue+".wav"
			_cache[cue]=load(path) if ResourceLoader.exists(path,"AudioStreamWAV") else null
	for i in range(VOICE_CAP):
		var a:=AudioStreamPlayer.new()
		var b:=AudioStreamPlayer3D.new()
		b.max_distance=36.0
		add_child(a)
		add_child(b)
		_free_2d.append(a)
		_free_3d.append(b)
	_warm=true
func _remove(index:int)->void:
	var p:Node=_voices[index].player
	p.stop()
	p.stream_paused=false
	p.stream=null
	p.volume_db=0.0
	if p is AudioStreamPlayer3D:
		p.position=Vector3.ZERO
		_free_3d.append(p)
	else:
		_free_2d.append(p)
	_voices.remove_at(index)
func advance(now_ms:int)->bool:
	if _settings.paused and _clock>=0 and now_ms!=_clock: return false
	return super.advance(now_ms)
func consume(event:Dictionary)->bool:
	var id=event.get("id")
	var kind=event.get("kind")
	var now=event.get("nowMs")
	var pos=event.get("position")
	if not _warm or not id is String or id.is_empty() or id.length()>128 or not kind is String or not KINDS.has(kind) or not now is int or now<0 or now<_clock or (pos!=null and (not pos is Vector3 or not pos.is_finite())):
		_counts.rejected+=1
		return false
	var cues:Array=KINDS[kind]
	var cue=event.get("cueId",cues[absi(id.hash())%cues.size()])
	if not cue is String or not cues.has(cue) or not advance(now): return false
	if _seen.has(id):
		_counts.duplicate+=1
		return false
	if _seen.size()>=4096:
		_counts.dropped+=1
		return false
	_seen[id]=now
	if _settings.paused or _settings.muted:
		_counts.dropped+=1
		return false
	var priority:=_priority(kind)
	var cooldown:int=45 if priority<3 else 120
	if now-int(_last.get(kind,-10000))<cooldown:
		_counts.throttled+=1
		return false
	if not _cache.get(cue) is AudioStreamWAV:
		_counts.missing+=1
		return false
	if _voices.size()>=_settings.maxVoices:
		var low:=_lowest()
		if _voices[low].priority>=priority:
			_counts.dropped+=1
			return false
		_remove(low)
	var ui:bool=kind.begins_with("ui") or kind.begins_with("loot")
	var spatial:bool=pos!=null and _settings.spatial and not ui and priority<4
	var p:Node
	if spatial:
		p=_free_3d.pop_back()
		p.global_position=pos
	else:
		p=_free_2d.pop_back()
	p.stream=_cache[cue]
	_lease+=1
	var voice:={"player":p,"priority":priority,"ui":ui,"end":now+ceili(p.stream.get_length()*1000.0),"cue":cue,"lease":_lease}
	_voices.append(voice)
	_mix(voice)
	if not simulate_playback: p.play()
	_last[kind]=now
	_counts.played+=1
	_reused+=1
	return true
func clear(keep_cache:bool=true)->void:
	while not _voices.is_empty(): _remove(_voices.size()-1)
	_seen.clear()
	_last.clear()
	_clock=-1
	if not keep_cache:_cache.clear()
	# Default retains warm streams; explicit false releases resources until prewarm().
func inspection()->Dictionary:
	var r:=super.inspection()
	r.merge({"pool2D":VOICE_CAP,"pool3D":VOICE_CAP,"free2D":_free_2d.size(),"free3D":_free_3d.size(),"warm":_warm,"cachedCues":_cache.size(),"leases":_reused,"simulated":simulate_playback})
	return r
func _exit_tree()->void:
	for voice in _voices:
		voice.player.stop()
		voice.player.stream=null
