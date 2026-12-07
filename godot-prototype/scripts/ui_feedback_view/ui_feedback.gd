extends Node
## A supplies verified UI events/context. Presentation clock independent of gameplay.
signal notice_changed(snapshot: Dictionary)
const Combat := preload("res://scripts/audio_feedback/combat_audio.gd")
const ROOT := "res://assets/edran_presentation/ui/"
const ACTIONS := ["open","close","section","equip","confirm","deny"]
const KINDS := ["open","close","section","equip","confirm","deny","proximity","objective"]
const DESCRIPTORS := {
	"open":{"label":"Menú abierto","symbol":"◇","tone":"neutral","priority":1,"cooldown":160,"hold":800},
	"close":{"label":"Menú cerrado","symbol":"◇","tone":"neutral","priority":1,"cooldown":160,"hold":800},
	"section":{"label":"Sección cambiada","symbol":"›","tone":"neutral","priority":1,"cooldown":120,"hold":700},
	"equip":{"label":"Equipo actualizado","symbol":"◆","tone":"success","priority":3,"cooldown":160,"hold":1250},
	"confirm":{"label":"Acción confirmada","symbol":"✓","tone":"success","priority":3,"cooldown":180,"hold":1250},
	"deny":{"label":"Acción denegada","symbol":"!","tone":"warning","priority":4,"cooldown":240,"hold":1500},
	"proximity":{"label":"Punto de interés cercano","symbol":"◈","tone":"neutral","priority":2,"cooldown":750,"hold":1200},
	"objective":{"label":"Objetivo actualizado","symbol":"✦","tone":"objective","priority":4,"cooldown":750,"hold":1800}
}
const POOL := 3
const LEDGER_LIMIT := 1024
const TARGET_LIMIT := 256
const MAX_CLOCK := 1000000000000
var simulate_playback := false # tests only; real AudioStreamPlayer by default
var _settings := {"master":1.0,"ui":0.65,"muted":false,"reducedMotion":false,"maxVoices":3,"sharedMaxVoices":16}
var _players: Array[Dictionary] = []
var _clock := -1
var _seen := {}
var _last := {}
var _target_last := {}
var _context := {}
var _notice := {}
var _cache := {}
var _peer: WeakRef
var _counts := {"accepted":0,"duplicates":0,"rejected":0,"throttled":0,"played":0,"muted":0,"dropped":0,"fallback":0,"missing":0,"preempted":0,"contextChanges":0}
func _ready() -> void:
	for i in range(POOL):
		var player := AudioStreamPlayer.new()
		player.name="UiFeedbackVoice%d"%i
		player.process_mode=Node.PROCESS_MODE_ALWAYS
		add_child(player)
		_players.append({"player":player,"kind":"","end":0,"started":0,"priority":0})
func configure(options: Dictionary) -> bool:
	var next := _settings.duplicate()
	for key in options:
		if not next.has(key): return false
		var value = options[key]
		if key in ["master","ui"]:
			if not (value is float or value is int) or not is_finite(float(value)) or value<0 or value>1: return false
		elif key in ["maxVoices","sharedMaxVoices"]:
			var limit: int = POOL if key=="maxVoices" else 16
			if not value is int or value<1 or value>limit: return false
		elif not value is bool: return false
		next[key]=value
	_settings=next
	if _settings.muted or _settings.master==0 or _settings.ui==0:
		for slot in _players: _stop(slot)
	else:
		_trim()
		_mix()
	notice_changed.emit(notice())
	return true
# Optional read-only binding to the REAL 001D manager. Never advance/clear/configure it.
func bind_combat_audio(peer: Node) -> bool:
	if peer==null:
		_peer=null
		return true
	if not is_instance_valid(peer) or not peer is Combat: return false
	_peer=weakref(peer)
	_trim()
	return true
func _peer_voices() -> int:
	if _peer==null: return 0
	var peer = _peer.get_ref()
	if not is_instance_valid(peer): return 0
	return int(peer.inspection().voices)
func _limit() -> int:
	return mini(_settings.maxVoices,maxi(0,_settings.sharedMaxVoices-_peer_voices()))
func _active() -> Array:
	return _players.filter(func(slot):return not slot.kind.is_empty())
func _lowest() -> Dictionary:
	var low: Dictionary={}
	for slot in _active():
		if low.is_empty() or slot.priority<low.priority or (slot.priority==low.priority and slot.started<low.started): low=slot
	return low
func _stop(slot: Dictionary) -> void:
	slot.player.stop()
	slot.player.stream=null
	slot.kind=""
	slot.priority=0
	slot.end=0
func _trim() -> void:
	while _active().size()>_limit(): _stop(_lowest())
func _mix() -> void:
	# Individual PCM peaks -9.37 dBFS; conservative further headroom.
	var gain:float=_settings.master*_settings.ui*.6
	for slot in _players: slot.player.volume_db=-80.0 if _settings.muted or gain<=0 else linear_to_db(gain)
func _reject() -> bool:
	_counts.rejected+=1
	return false
func _valid_clock(now: Variant) -> bool:
	return now is int and now>=0 and now>=_clock and now<=MAX_CLOCK
func _valid_id(id: Variant, allow_empty: bool=false) -> bool:
	return id is String and id.length()<=128 and (allow_empty or not id.is_empty()) and not "\n" in id and not "\r" in id
func _valid_label(label: Variant) -> bool:
	return label is String and label.length()<=90 and not "\n" in label and not "\r" in label and not "\t" in label
func advance(now_ms: int) -> bool:
	if not _valid_clock(now_ms): return false
	var previous_clock:=_clock
	_clock=now_ms
	for slot in _players:
		if not slot.kind.is_empty() and now_ms>=slot.end: _stop(slot)
	for id in _seen.keys():
		if now_ms-int(_seen[id])>30000: _seen.erase(id)
	for id in _target_last.keys():
		if now_ms-int(_target_last[id])>10000: _target_last.erase(id)
	_trim()
	if not _notice.is_empty():
		if now_ms>=_notice.end:
			_notice.clear()
			notice_changed.emit(notice())
		elif not _settings.reducedMotion and now_ms!=previous_clock and previous_clock-_notice.start<100:
			notice_changed.emit(notice())
	return true
# UI receipts only; hover and key-repeat are not events.
func consume(event: Dictionary) -> bool:
	var id=event.get("id")
	var kind=event.get("kind")
	var now=event.get("nowMs")
	var label=event.get("label","")
	if not is_node_ready() or not _valid_id(id) or not kind is String or kind not in ACTIONS or not _valid_clock(now) or not _valid_label(label): return _reject()
	advance(now)
	if _seen.has(id):
		_counts.duplicates+=1
		return false
	if _seen.size()>=LEDGER_LIMIT:
		_counts.dropped+=1
		return false
	_seen[id]=now
	_counts.accepted+=1
	_dispatch(kind,label)
	return true
# Snapshot polling is silent except edges/advancing objective; initial objective is silent.
func set_context(snapshot: Dictionary) -> bool:
	var prox=snapshot.get("proximityId")
	var obj=snapshot.get("objectiveId")
	var rev=snapshot.get("objectiveRevision")
	var now=snapshot.get("nowMs")
	var p_label=snapshot.get("proximityLabel","")
	var o_label=snapshot.get("objectiveLabel","")
	if not is_node_ready() or not _valid_id(prox,true) or not _valid_id(obj,true) or not rev is int or rev<0 or rev>MAX_CLOCK or not _valid_clock(now) or not _valid_label(p_label) or not _valid_label(o_label): return _reject()
	if not _context.is_empty() and obj==_context.objectiveId and rev<_context.objectiveRevision: return _reject()
	advance(now)
	var previous:=_context.duplicate()
	_context={"proximityId":prox,"objectiveId":obj,"objectiveRevision":rev,"nowMs":now}
	var changed:bool=previous.is_empty() or previous.proximityId!=prox or previous.objectiveId!=obj or previous.objectiveRevision!=rev
	if changed: _counts.contextChanges+=1
	# Proximity exits and duplicate polls produce no sound. Re-enter cooldown per target.
	if not prox.is_empty() and prox!=previous.get("proximityId",""):
		if _target_last.has(prox) and now-int(_target_last[prox])<3000:
			_counts.throttled+=1
		elif _target_last.size()<TARGET_LIMIT or _target_last.has(prox):
			_target_last[prox]=now
			_dispatch("proximity",p_label)
		else: _counts.dropped+=1
	if not previous.is_empty() and not obj.is_empty() and (obj!=previous.objectiveId or rev>previous.objectiveRevision):
		_dispatch("objective",o_label)
	return true
func _dispatch(kind: String, label: String) -> void:
	var spec: Dictionary=DESCRIPTORS[kind]
	if _clock-int(_last.get(kind,-10000))<spec.cooldown:
		_counts.throttled+=1
		return
	_last[kind]=_clock
	# Equal/higher priority replaces previous; low priority cannot erase warning/objective.
	if _notice.is_empty() or spec.priority>=_notice.priority:
		_notice={"kind":kind,"message":spec.label if label.is_empty() else label,"symbol":spec.symbol,
			"tone":spec.tone,"priority":spec.priority,"start":_clock,"end":_clock+spec.hold}
		notice_changed.emit(notice())
	if _settings.muted or _settings.master==0 or _settings.ui==0:
		_counts.muted+=1
		return
	_play(kind,spec.priority)
func _stream(kind: String) -> AudioStreamWAV:
	if _cache.has(kind): return _cache[kind]
	var path:=ROOT+kind+".wav"
	var stream: AudioStreamWAV=null
	if ResourceLoader.exists(path): stream=load(path) as AudioStreamWAV
	# Only semantic equivalents from D's existing combat audio. Never play a success for a failure.
	if stream==null and kind in ["confirm","deny"]:
		var old: String = "ui_confirm" if kind=="confirm" else "ui_error"
		var original: String=Combat.ROOT+Combat.KINDS[old][0]+".wav"
		if ResourceLoader.exists(original): stream=load(original) as AudioStreamWAV
		if stream!=null: _counts.fallback+=1
	if stream!=null: _cache[kind]=stream
	return stream
func _play(kind: String, priority: int) -> void:
	var stream:=_stream(kind)
	if stream==null:
		_counts.missing+=1
		return
	var limit:=_limit()
	if limit<=0:
		_counts.dropped+=1
		return
	var slot: Dictionary={}
	if _active().size()>=limit:
		slot=_lowest()
		if slot.priority>=priority:
			_counts.dropped+=1
			return
		_stop(slot)
		_counts.preempted+=1
	else:
		for candidate in _players:
			if candidate.kind.is_empty():
				slot=candidate
				break
	if slot.is_empty():
		_counts.dropped+=1
		return
	slot.kind=kind
	slot.priority=priority
	slot.started=_clock
	slot.end=_clock+ceili(stream.get_length()*1000)
	slot.player.stream=stream
	_mix()
	if not simulate_playback: slot.player.play()
	_counts.played+=1
func notice() -> Dictionary:
	if _notice.is_empty(): return {"active":false,"kind":"","message":"","symbol":"","tone":"neutral","offsetPx":0.0,"opacity":1.0,"remainingMs":0}
	var elapsed: int=_clock-_notice.start
	var reduced: bool=_settings.reducedMotion
	var fade:=clampf(float(elapsed)/100.0,0,1)
	return {"active":true,"kind":_notice.kind,"message":_notice.message,"symbol":_notice.symbol,"tone":_notice.tone,
		"offsetPx":0.0 if reduced else 5.0*(1.0-fade),"opacity":1.0 if reduced else .78+.22*fade,
		"remainingMs":maxi(0,_notice.end-_clock)}
func clear() -> void:
	for slot in _players: _stop(slot)
	_seen.clear()
	_last.clear()
	_target_last.clear()
	_context.clear()
	_notice.clear()
	_cache.clear()
	_clock=-1
	notice_changed.emit(notice())
func inspection() -> Dictionary:
	var result:=_counts.duplicate()
	result.merge({"clock":_clock,"voices":_active().size(),"poolSize":_players.size(),"activeKinds":_active().map(func(s):return s.kind),
		"effectiveMaxVoices":_limit(),"peerVoices":_peer_voices(),"seen":_seen.size(),"targetLedger":_target_last.size(),
		"settings":_settings.duplicate(),"context":_context.duplicate(),"notice":notice()})
	return result
func _exit_tree() -> void:
	for slot in _players: _stop(slot)
