extends "res://scripts/ambient_audio/ambient_director.gd"
## Replaces 002D director, never runs alongside it. Same public API and four players.
const REGION_ROOT="res://assets/edran_region_audio_v2/"
const CACHE_CAP=20
var _region_data:Dictionary={}
var _streams:Dictionary={}
var _fallbacks:=0
func _ready()->void:
	super._ready()
	simulate_playback=simulate_playback or DisplayServer.get_name()=="headless"
	var d:Variant=JSON.parse_string(FileAccess.get_file_as_string(REGION_ROOT+"manifest.json"))
	if d is Dictionary and d.get("schema")=="edran-region-audio-2": _region_data=d
func _region_variant(zone_id:String,biome:String)->String:
	var region:=Region.get_region(zone_id)
	if region.is_empty() or region.biome!=biome: return ""
	var id:String=_region_data.get("zoneVariants",{}).get(zone_id,"")
	var row:Dictionary=_region_data.get("loops",{}).get(id,{})
	if row.is_empty() or row.biome!=biome or row.file!=id+".wav": return ""
	return id
func _loop(path:String,region_loop:bool)->AudioStream:
	if _streams.has(path): return _streams[path]
	if _streams.size()>=CACHE_CAP or not ResourceLoader.exists(path): return null
	var source:=load(path) as AudioStream
	if region_loop:
		if not source is AudioStreamWAV: return null
		var wav:=source.duplicate() as AudioStreamWAV
		var length:=roundi(wav.get_length()*wav.mix_rate)
		if length<2: return null
		wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin=0
		wav.loop_end=length
		_streams[path]=wav
	else:
		if not source is AudioStreamOggVorbis: return null
		var ogg:=source.duplicate() as AudioStreamOggVorbis
		ogg.loop=true
		_streams[path]=ogg
	return _streams[path]
func warmup(zone_ids:Array)->Dictionary:
	# Explicit loading at a safe transition, not per frame/action.
	if not is_node_ready() or zone_ids.size()>35: return {}
	var paths:Dictionary={}
	for id in zone_ids:
		if not id is String: return {}
		var reg:=Region.get_region(id)
		if reg.is_empty(): return {}
		var variant:=_region_variant(id,reg.biome)
		if not variant.is_empty(): paths[REGION_ROOT+variant+".wav"]=true
	var missing:Array[String]=[]
	for path in paths:
		if _loop(path,true)==null: missing.append(path)
	return {"requested":paths.size(),"missing":missing,"cache":_streams.size()}
func advance(now_ms:int)->bool:
	if _settings.paused and _clock>=0 and now_ms!=_clock: return false
	return super.advance(now_ms)
func set_context(snapshot:Dictionary)->bool:
	var z:Variant=snapshot.get("zoneId")
	var b:Variant=snapshot.get("biome")
	var mode:Variant=snapshot.get("mode")
	var now:Variant=snapshot.get("nowMs")
	var paused:Variant=snapshot.get("paused")
	if not is_node_ready() or not z is String or not b is String or not mode is String or mode not in MODES or not now is int or now<0 or now<_clock or not paused is bool: return false
	if _settings.paused and _clock>=0 and now!=_clock: return false
	var old_amb:=_ambience_for(z,b)
	if old_amb.is_empty(): return false
	var variant:=_region_variant(z,b)
	var amb:=old_amb
	var region_stream:AudioStream
	if not variant.is_empty():
		region_stream=_loop(REGION_ROOT+variant+".wav",true)
		if region_stream!=null: amb="region/"+variant
	var loaded:Dictionary={}
	if amb!=_target.ambience:
		var stream:=region_stream if region_stream!=null else _loop(ROOT+"ambience/"+old_amb+".ogg",false)
		if stream==null:
			_missing+=1
			return false
		loaded["ambience"]=stream
	if mode!=_target.music:
		var stream:=_loop(ROOT+"music/"+mode+".ogg",false)
		if stream==null:
			_missing+=1
			return false
		loaded["music"]=stream
	if not advance(now): return false
	if not variant.is_empty() and region_stream==null and amb!=_target.ambience: _fallbacks+=1
	_settings.paused=paused
	for channel in loaded:
		_switch(channel,amb if channel=="ambience" else mode,loaded[channel],now)
	_context={"zoneId":z,"biome":b,"mode":mode,"paused":paused,"nowMs":now}
	_mix()
	return true
func inspection()->Dictionary:
	# 002D inspection reads .loop directly; WAV has loop_mode instead.
	var channels:Dictionary={}
	for channel in _slots:
		var rows:Array=[]
		for slot in _slots[channel]:
			var stream:AudioStream=slot.player.stream
			var loop:=false
			if stream is AudioStreamWAV: loop=stream.loop_mode!=AudioStreamWAV.LOOP_DISABLED
			elif stream is AudioStreamOggVorbis: loop=stream.loop
			rows.append({"id":slot.id,"weight":slot.weight,"db":slot.player.volume_db,"paused":_settings.paused if simulate_playback else slot.player.stream_paused,"loop":loop})
		channels[channel]=rows
	return {"context":_context.duplicate(),"target":_target.duplicate(),"channels":channels,"settings":_settings.duplicate(),"starts":_starts,"missing":_missing,"clock":_clock,"players":get_child_count(),"cached":_streams.size(),"fallbacks":_fallbacks}
func clear()->void:
	super.clear()
	# Keep cached loops across visits; clear on destruction only.
