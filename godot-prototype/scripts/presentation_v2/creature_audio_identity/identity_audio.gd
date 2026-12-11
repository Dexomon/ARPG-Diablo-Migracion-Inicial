extends "res://scripts/presentation_v2/action_feedback_pool/pooled_audio.gd"
## One replacement pool, not a new sink. The existing scheduler retains priority/caps.
const BANK_ROOT="res://assets/edran_creature_audio_identity_v2/"
const SEMANTICS=["presence","attack","defeat"]
var _identity_streams:Dictionary={}
var _identity_rows:Dictionary={}
var _identity_fallbacks:=0
func _ready()->void:
	super._ready()
	var d:Variant=JSON.parse_string(FileAccess.get_file_as_string(BANK_ROOT+"manifest.json"))
	if d is Dictionary and d.get("schema")=="edran-creature-audio-1":
		for r in d.rows: _identity_rows[r.family+"/"+r.semantic]=r
func warmup_identity(families:Array)->Dictionary:
	if not is_node_ready() or families.size()>22: return {}
	for family in families:
		if not family is String or not _identity_rows.has(family+"/presence"): return {}
	var bank:=load(BANK_ROOT+"bank.wav") as AudioStreamWAV if ResourceLoader.exists(BANK_ROOT+"bank.wav","AudioStreamWAV") else null
	if bank==null or bank.format!=AudioStreamWAV.FORMAT_16_BITS or bank.stereo or bank.mix_rate!=11025 or bank.data.size()!=465696: return {"cached":_identity_streams.size(),"missing":families.duplicate()}
	var data:PackedByteArray=bank.data
	for family in families:
		for semantic in SEMANTICS:
			var key:String=family+"/"+semantic
			if _identity_streams.has(key): continue
			var r:Dictionary=_identity_rows[key]
			var start:=int(r.startSample)*2
			var end:=start+int(r.samples)*2
			if start<0 or end>data.size() or end<=start: continue
			var stream:=AudioStreamWAV.new()
			stream.format=AudioStreamWAV.FORMAT_16_BITS
			stream.mix_rate=11025
			stream.stereo=false
			stream.loop_mode=AudioStreamWAV.LOOP_DISABLED
			stream.data=data.slice(start,end)
			_identity_streams[key]=stream
	return {"cached":_identity_streams.size(),"missing":[]}
func consume(event:Dictionary)->bool:
	if not event.has("creatureFamily") and not event.has("creatureSemantic"): return super.consume(event)
	var family:Variant=event.get("creatureFamily")
	var semantic:Variant=event.get("creatureSemantic")
	var kind:Variant=event.get("kind")
	if event.get("confirmed")!=true or not family is String or semantic not in SEMANTICS or not _identity_rows.has(family+"/"+semantic): return false
	# Presence has no canonical cue: explicit presence-only event shares the low-priority melee audio throttle.
	if (semantic=="presence" and kind!="creature_presence") or (semantic=="attack" and kind not in ["melee","projectile"]) or (semantic=="defeat" and kind!="death"): return false
	var key:String=family+"/"+semantic
	var stream:AudioStreamWAV=_identity_streams.get(key)
	var projected:=event.duplicate(true)
	if semantic=="presence": projected.kind="melee"
	var cue:String=KINDS[projected.kind][0]
	projected["cueId"]=cue
	if stream==null:
		if semantic=="presence": return false # never fabricate a presence fallback
		_identity_fallbacks+=1
		return super.consume(projected)
	# Existing pool selects only canonical kinds/cues; replace this local cache entry synchronously.
	# Active voices retain their own resource references; restore cache even on a rejected lease.
	var existed:=_cache.has(cue)
	var original:Variant=_cache.get(cue)
	_cache[cue]=stream
	var ok:=super.consume(projected)
	if existed: _cache[cue]=original
	else: _cache.erase(cue)
	return ok
func inspection()->Dictionary:
	return super.inspection().merged({"identityCached":_identity_streams.size(),"identityPcmBytes":_identity_streams.size()*7056,"identityFallbacks":_identity_fallbacks},true)
func release_identity()->void:
	clear()
	_identity_streams.clear()
