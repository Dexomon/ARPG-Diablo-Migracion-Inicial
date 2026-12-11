extends Node3D
## Presentation-only bounded voice manager; clock supplied by integrator.
const ROOT := "res://assets/edran_audio/sfx/"
const KINDS := {
	"melee":["melee","melee_alt"], "projectile":["projectile"], "impact":["impact","impact_alt"],
	"block":["block"], "critical":["critical"], "dodge":["dodge"], "fire":["fire"], "ice":["ice"],
	"shock":["shock"], "poison":["poison"], "void":["void"], "blood":["blood"], "arcane":["arcane"],
	"elite_warning":["elite_warning"], "boss_warning":["boss_warning"], "death":["death"], "heal":["heal"],
	"loot_common":["loot_common"], "loot_magic":["loot_magic"], "loot_rare":["loot_rare"],
	"loot_legendary":["loot_legendary"], "loot_set":["loot_set"], "ui_confirm":["ui_confirm"], "ui_error":["ui_error"]
}
var simulate_playback := false # only the headless gameplay adapter opts in
var _settings := {"master":1.0,"sfx":0.8,"ui":0.7,"muted":false,"paused":false,"spatial":true,"maxVoices":16}
var _clock := -1
var _seen := {}
var _last := {}
var _voices: Array[Dictionary] = []
var _cache := {}
var _counts := {"played":0,"duplicate":0,"throttled":0,"dropped":0,"missing":0,"rejected":0}
func configure(settings: Dictionary) -> bool:
	var next := _settings.duplicate()
	for k in settings:
		if not next.has(k): return false
		var v = settings[k]
		if k in ["master","sfx","ui"]:
			if not (v is float or v is int) or not is_finite(float(v)) or v < 0 or v > 1: return false
		elif k == "maxVoices":
			if not v is int or v < 1 or v > 16: return false
		elif not v is bool: return false
		next[k] = v
	_settings = next
	while _voices.size() > _settings.maxVoices: _remove(_lowest())
	for voice in _voices: _mix(voice)
	return true
func _priority(kind: String) -> int:
	if kind == "boss_warning": return 5
	if kind == "elite_warning": return 4
	if kind.begins_with("loot") or kind.begins_with("ui") or kind == "critical": return 3
	if kind in ["death","block","dodge","heal"]: return 2
	return 1
func _mix(voice: Dictionary) -> void:
	var gain: float = _settings.master * (_settings.ui if voice.ui else _settings.sfx)
	voice.player.volume_db = -80.0 if _settings.muted or gain <= 0 else linear_to_db(gain)
	voice.player.stream_paused = _settings.paused
func _lowest() -> int:
	var index := 0
	for i in range(1,_voices.size()):
		if _voices[i].priority < _voices[index].priority: index = i
	return index
func _remove(index: int) -> void:
	var p: Node = _voices[index].player
	p.stop()
	p.stream = null
	remove_child(p)
	p.queue_free()
	_voices.remove_at(index)
func advance(now_ms: int) -> bool:
	if now_ms < 0 or now_ms < _clock: return false
	_clock = now_ms
	for i in range(_voices.size()-1,-1,-1):
		if now_ms >= _voices[i].end: _remove(i)
	for id in _seen.keys():
		if now_ms - int(_seen[id]) > 30000: _seen.erase(id)
	return true
## Load once while constructing the session, not during the first hit/pickup.
## Keep references through regional transitions; clear() still releases by default.
func prewarm() -> int:
	for kind in KINDS:
		for cue in KINDS[kind]:
			if _cache.has(cue): continue
			var path: String=ROOT+cue+".wav"
			if ResourceLoader.exists(path):
				var stream:=load(path) as AudioStreamWAV
				if stream!=null: _cache[cue]=stream
	return _cache.size()

func consume(event: Dictionary) -> bool:
	var id = event.get("id")
	var kind = event.get("kind")
	var now = event.get("nowMs")
	var pos = event.get("position")
	if not id is String or id.is_empty() or id.length() > 128 or not kind is String or not KINDS.has(kind) or not now is int or now < 0 or now < _clock or (pos != null and (not pos is Vector3 or not pos.is_finite())):
		_counts.rejected += 1
		return false
	var cues: Array = KINDS[kind]
	var cue = event.get("cueId",cues[absi(id.hash()) % cues.size()])
	if not cue is String or not cues.has(cue): return false
	advance(now)
	if _seen.has(id):
		_counts.duplicate += 1
		return false
	if _seen.size() >= 4096:
		_counts.dropped += 1
		return false
	_seen[id] = now
	if _settings.paused or _settings.muted:
		_counts.dropped += 1
		return false
	var priority := _priority(kind)
	var cooldown: int = 45 if priority < 3 else 120
	if now - int(_last.get(kind,-10000)) < cooldown:
		_counts.throttled += 1
		return false
	if not _cache.has(cue):
		var path: String = ROOT + cue + ".wav"
		if ResourceLoader.exists(path):
			_cache[cue] = load(path)
	if not _cache.get(cue) is AudioStreamWAV:
		_counts.missing += 1
		return false
	if _voices.size() >= _settings.maxVoices:
		var low := _lowest()
		if _voices[low].priority >= priority:
			_counts.dropped += 1
			return false
		_remove(low)
	var ui: bool = kind.begins_with("ui") or kind.begins_with("loot")
	var p: Node
	if pos != null and _settings.spatial and not ui and priority < 4:
		p = AudioStreamPlayer3D.new()
		p.max_distance = 36.0
	else: p = AudioStreamPlayer.new()
	add_child(p)
	if p is Node3D: p.global_position = pos
	p.stream = _cache[cue]
	var voice := {"player":p,"priority":priority,"ui":ui,"end":now+ceili(p.stream.get_length()*1000.0),"cue":cue}
	_voices.append(voice)
	_mix(voice)
	if not simulate_playback: p.play()
	_last[kind] = now
	_counts.played += 1
	return true
func clear(keep_cache: bool=false) -> void:
	while not _voices.is_empty(): _remove(_voices.size()-1)
	_seen.clear()
	_last.clear()
	if not keep_cache: _cache.clear()
	_clock = -1
func inspection() -> Dictionary:
	var result := _counts.duplicate()
	result.merge({"voices":_voices.size(),"maxVoices":_settings.maxVoices,"clock":_clock,"seen":_seen.size(),"settings":_settings.duplicate(),"cachedCues":_cache.size(),"cues":_voices.map(func(v): return v.cue)})
	return result
