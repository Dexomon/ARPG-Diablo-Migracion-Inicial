extends Node
const World := preload("res://scripts/world_core/world_catalog.gd")
const Region := preload("res://scripts/region_core/region_catalog.gd")
const Dungeon := preload("res://scripts/dungeons/dungeon_catalog.gd")
const ROOT := "res://assets/edran_audio/"
const MODES := ["exploration","combat","boss"]
var simulate_playback := false # only the headless gameplay adapter opts in
var _settings := {"master":1.0,"music":0.55,"ambience":0.6,"muted":false,"paused":false,"fadeMs":800}
var _slots := {"ambience":[],"music":[]}
var _target := {"ambience":"","music":""}
var _context := {}
var _clock := -1
var _starts := 0
var _missing := 0
func configure(settings: Dictionary) -> bool:
	var next := _settings.duplicate()
	for k in settings:
		if not next.has(k): return false
		var v = settings[k]
		if k in ["master","music","ambience"]:
			if not (v is int or v is float) or not is_finite(float(v)) or v < 0 or v > 1: return false
		elif k == "fadeMs":
			if not v is int or v < 100 or v > 3000: return false
		elif not v is bool: return false
		next[k] = v
	_settings = next
	_mix()
	return true
func _ready() -> void:
	for channel in _slots:
		for i in range(2):
			var p := AudioStreamPlayer.new()
			add_child(p)
			_slots[channel].append({"player":p,"id":"","weight":0.0,"from":0.0,"to":0.0,"start":0,"end":0})
func _ambience_for(zone_id: String, biome: String) -> String:
	var zone := World.get_zone(zone_id)
	if zone.is_empty():
		return "interior" if not Dungeon.get_activity(zone_id).is_empty() and biome=="interior" else ""
	if zone.kind=="hub": return "refuge" if biome=="refuge" else ""
	if zone.kind=="interior": return "interior" if biome=="interior" else ""
	var region := Region.get_region(zone_id)
	if region.biome != biome: return ""
	return "interior" if zone.kind in ["cave","mine","house","basement","lair"] else biome
func set_context(snapshot: Dictionary) -> bool:
	var z = snapshot.get("zoneId")
	var b = snapshot.get("biome")
	var mode = snapshot.get("mode")
	var now = snapshot.get("nowMs")
	var paused = snapshot.get("paused")
	if not is_node_ready() or not z is String or not b is String or not mode is String or not MODES.has(mode) or not now is int or now < 0 or now < _clock or not paused is bool: return false
	var amb := _ambience_for(z,b)
	if amb.is_empty(): return false
	# Load both before altering context: missing assets are explicit, previous mix retained.
	var loaded := {}
	for channel in ["ambience","music"]:
		var id: String = amb if channel=="ambience" else mode
		if id == _target[channel]: continue
		var path: String = ROOT+channel+"/"+id+".ogg"
		if not ResourceLoader.exists(path):
			_missing+=1
			return false
		var stream = load(path)
		if not stream is AudioStreamOggVorbis:
			_missing+=1
			return false
		stream=stream.duplicate()
		stream.loop=true
		loaded[channel]=stream
	advance(now)
	_settings.paused=paused
	for channel in loaded:
		_switch(channel,amb if channel=="ambience" else mode,loaded[channel],now)
	_context={"zoneId":z,"biome":b,"mode":mode,"paused":paused,"nowMs":now}
	_mix()
	return true
func _switch(channel: String,id: String,stream: AudioStream,now: int) -> void:
	var slots: Array = _slots[channel]
	var winner: Dictionary = slots[0]
	if slots[1].id==id or (slots[0].id!=id and slots[1].weight < slots[0].weight): winner=slots[1]
	if winner.id != id:
		winner.player.stop()
		winner.player.stream=stream
		winner.id=id
		winner.weight=0.0
		winner.player.volume_db=-80
		if not simulate_playback: winner.player.play()
		_starts+=1
	for slot in slots:
		slot.from=slot.weight
		slot.to=1.0 if slot==winner else 0.0
		slot.start=now
		slot.end=now+_settings.fadeMs
	_target[channel]=id
func advance(now_ms: int) -> bool:
	if now_ms<0 or now_ms<_clock: return false
	_clock=now_ms
	for channel in _slots:
		for slot in _slots[channel]:
			if slot.id.is_empty(): continue
			var t := clampf(float(now_ms-slot.start)/maxi(1,slot.end-slot.start),0,1)
			slot.weight=lerpf(slot.from,slot.to,t)
			if t>=1.0 and slot.to==0.0:
				slot.player.stop()
				slot.player.stream=null
				slot.id=""
	_mix()
	return true
func _mix() -> void:
	for channel in _slots:
		for slot in _slots[channel]:
			var gain: float=slot.weight*_settings.master*_settings[channel]
			slot.player.volume_db=-80.0 if _settings.muted or gain<=0 else linear_to_db(gain)
			slot.player.stream_paused=_settings.paused
func clear() -> void:
	for channel in _slots:
		for slot in _slots[channel]:
			slot.player.stop()
			slot.player.stream=null
			slot.id=""
			slot.weight=0.0
			slot.from=0.0
			slot.to=0.0
		_target[channel]=""
	_context={}
	_clock=-1
func inspection() -> Dictionary:
	var channels := {}
	for c in _slots:
		var rows := []
		for slot in _slots[c]:
			rows.append({"id":slot.id,"weight":slot.weight,"db":slot.player.volume_db,"paused":_settings.paused if simulate_playback else slot.player.stream_paused,"loop":slot.player.stream != null and slot.player.stream.loop})
		channels[c]=rows
	return {"context":_context.duplicate(),"target":_target.duplicate(),"channels":channels,"settings":_settings.duplicate(),"starts":_starts,"missing":_missing,"clock":_clock,"players":get_child_count()}
