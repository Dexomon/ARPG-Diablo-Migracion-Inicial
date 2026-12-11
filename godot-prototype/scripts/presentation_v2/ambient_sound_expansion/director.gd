extends "res://scripts/presentation_v2/region_audio/region_director.gd"
## Replacement for 038D, not an extra director. Same four players.
const EXPANSION_ROOT="res://assets/edran_ambient_sound_expansion_v2/"
const EXPANDED_CAP=20
const BIOMES=["forest","ash","frost","citadel","abyss"]
const ENVIRONMENTS=["open","sheltered","settlement","depths"]
var _expanded:Dictionary={}
var _expanded_rows:Dictionary={}
var _expanded_fallbacks:=0
func _ready()->void:
	super._ready()
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(EXPANSION_ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-ambient-expansion-1":
		for row in raw.rows: _expanded_rows[row.id]=row
func warmup_expansion(ids:Array)->Dictionary:
	if not is_node_ready() or ids.size()>EXPANDED_CAP: return {}
	for id in ids:
		if not id is String or not _expanded_rows.has(id): return {}
	var missing:Array[String]=[]
	for id in ids:
		if _expanded.has(id): continue
		var path:String=EXPANSION_ROOT+id+".wav"
		if _expanded.size()>=EXPANDED_CAP or not ResourceLoader.exists(path,"AudioStreamWAV"):
			missing.append(id)
			continue
		var source:=load(path) as AudioStreamWAV
		if source==null or source.mix_rate!=11025 or source.stereo or absf(source.get_length()-4.0)>.001:
			missing.append(id)
			continue
		var wav:=source.duplicate() as AudioStreamWAV
		wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin=0
		wav.loop_end=44100
		_expanded[id]=wav
	return {"requested":ids.size(),"cached":_expanded.size(),"missing":missing}
func set_context(snapshot:Dictionary)->bool:
	if not snapshot.has("ambientEnvironment") and not snapshot.has("actIndex"):
		return super.set_context(snapshot)
	var z:Variant=snapshot.get("zoneId")
	var b:Variant=snapshot.get("biome")
	var mode:Variant=snapshot.get("mode")
	var now:Variant=snapshot.get("nowMs")
	var paused:Variant=snapshot.get("paused")
	var act:Variant=snapshot.get("actIndex")
	var env:Variant=snapshot.get("ambientEnvironment")
	if not is_node_ready() or snapshot.get("environmentConfirmed")!=true or not act is int or act<0 or act>=5 or env not in ENVIRONMENTS or not z is String or not b is String or mode not in MODES or not now is int or now<0 or now<_clock or not paused is bool: return false
	if _settings.paused and _clock>=0 and now!=_clock: return false
	if _ambience_for(z,b).is_empty(): return false
	var region:=Region.get_region(z)
	if not region.is_empty() and region.biome!=BIOMES[act]: return false
	var id:String=BIOMES[act]+"_"+env
	if not _expanded.has(id):
		# No loading expanded WAV in a transition callback. Retain canonical fallback.
		var ok:=super.set_context(snapshot)
		if ok: _expanded_fallbacks+=1
		return ok
	var music:AudioStream
	if mode!=_target.music:
		music=_loop(ROOT+"music/"+mode+".ogg",false)
		if music==null: return false
	if not advance(now): return false
	_settings.paused=paused
	if "expanded/"+id!=_target.ambience: _switch("ambience","expanded/"+id,_expanded[id],now)
	if music!=null: _switch("music",mode,music,now)
	_context={"zoneId":z,"biome":b,"mode":mode,"nowMs":now,"paused":paused,"actIndex":act,"ambientEnvironment":env}
	_mix()
	return true
func inspection()->Dictionary:
	return super.inspection().merged({"expandedCached":_expanded.size(),"expandedFallbacks":_expanded_fallbacks,"expandedPcmBytes":_expanded.size()*88200},true)
func release_expansion()->void:
	clear()
	_expanded.clear()
