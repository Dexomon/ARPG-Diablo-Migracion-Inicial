extends RefCounted
## Opt-in instrumentation. One instance per disposable reproducible run.
## Does not change authority, spawn caps, input, or saves.
const MAX_FRAMES:=4096
const PHASES:=["activation","first_action","population","fx","hud","audio"]
var _meta:Dictionary={}
var _samples:Array[int]=[]
var _phases:Dictionary={}
var _peak:Dictionary={}
var _last_frame:=0
var _truncated:=false

static func no_save_requested(args:PackedStringArray)->bool:
	return "--no-save" in args

func begin_case(meta:Dictionary,args:PackedStringArray)->bool:
	if not no_save_requested(args):return false
	for key in ["mapId","seed","routeId","mode","source","classId","difficulty"]:
		if not meta.has(key):return false
	if not meta.mapId is String or meta.mapId.is_empty() or not meta.seed is int or not meta.routeId is String or meta.routeId.is_empty() or not meta.mode in ["campaign","expedition"] or not meta.source is String or meta.source.is_empty() or not meta.classId is String or meta.classId.is_empty() or not meta.difficulty is int or meta.difficulty<0:
		return false
	_meta=meta.duplicate(true)
	_samples.clear()
	_phases.clear()
	_peak.clear()
	_last_frame=0
	_truncated=false
	return true

func measure(phase:String, operation:Callable)->Variant:
	if _meta.is_empty() or phase not in PHASES or not operation.is_valid():return null
	var started:=Time.get_ticks_usec()
	var value:Variant=operation.call()
	var elapsed:=Time.get_ticks_usec()-started
	if not _phases.has(phase):_phases[phase]=[]
	if _phases[phase].size()<MAX_FRAMES:_phases[phase].append(elapsed)
	else:_truncated=true
	return value

## Call once from existing loop after warmup. Wall time between marks is
## not GPU time, physics time or isolated activation duration.
func mark_frame(counters:Dictionary={}) -> void:
	if _meta.is_empty():return
	var now:=Time.get_ticks_usec()
	if _last_frame>0:
		if _samples.size()<MAX_FRAMES:_samples.append(now-_last_frame)
		else:_truncated=true
	_last_frame=now
	for key in counters:
		var value:Variant=counters[key]
		if (value is int or value is float) and is_finite(value) and value>=0:
			_peak[key]=maxf(float(_peak.get(key,0)),float(value))
	_peak.nodes=maxf(float(_peak.get("nodes",0)),Performance.get_monitor(Performance.OBJECT_NODE_COUNT))
	_peak.resources=maxf(float(_peak.get("resources",0)),Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT))

func reset_frame_clock()->void:
	_last_frame=0

static func _summary(values:Array)->Dictionary:
	if values.is_empty():return {"count":0}
	var sorted:=values.duplicate()
	sorted.sort()
	var n:=sorted.size()
	return {"count":n,"minUsec":sorted[0],"p50Usec":sorted[ceili(n*.5)-1],"p95Usec":sorted[ceili(n*.95)-1],"p99Usec":sorted[ceili(n*.99)-1],"maxUsec":sorted[-1]}

func report()->Dictionary:
	if _meta.is_empty():return {}
	var by_phase:={}
	for phase in _phases:by_phase[phase]=_summary(_phases[phase])
	return {"case":_meta.duplicate(true),"environment":{"engine":Engine.get_version_info().string,"display":DisplayServer.get_name(),"cpu":OS.get_processor_name(),"os":OS.get_name(),"headless":DisplayServer.get_name()=="headless"},"frameWall":_summary(_samples),"phaseCPUWall":by_phase,"peakCounters":_peak.duplicate(true),"truncated":_truncated,"gpuMeasured":false}

static func compare(baseline:Dictionary, expanded:Dictionary)->Dictionary:
	if baseline.is_empty() or expanded.is_empty():return {"comparable":false,"reason":"missing report"}
	var a:Dictionary=baseline.get("case",{})
	var b:Dictionary=expanded.get("case",{})
	for key in ["mapId","seed","routeId","mode","classId","difficulty"]:
		if not a.has(key) or a[key]!=b.get(key):return {"comparable":false,"reason":"case mismatch: "+key}
	if baseline.get("environment")!=expanded.get("environment"):return {"comparable":false,"reason":"environment mismatch"}
	if a.get("source")==b.get("source"):return {"comparable":false,"reason":"same source"}
	if baseline.get("truncated",false) or expanded.get("truncated",false):return {"comparable":false,"reason":"truncated"}
	var x:Dictionary=baseline.get("frameWall",{})
	var y:Dictionary=expanded.get("frameWall",{})
	if x.get("count",0)<2 or x.get("count")!=y.get("count"):return {"comparable":false,"reason":"unequal or insufficient frame counts"}
	return {"comparable":true,"baseline":baseline.duplicate(true),"expanded":expanded.duplicate(true)}

## Read actual public population inspection and actor-local feedback pools.
## Host passes existing actor list, not tree-wide repeated enumeration.
static func counters(population:Dictionary, actors:Array, audio:Dictionary={}, ui:Dictionary={}) -> Dictionary:
	var out:={}
	for key in ["active","dormant","pending","lastBatch","lastTickUsec","distanceChecks","pendingGroups"]:
		if population.has(key) and population[key] is int and population[key]>=0:out[key]=population[key]
	for actor in actors:
		if not is_instance_valid(actor) or actor.is_queued_for_deletion():continue
		var feedback:Variant=actor.get("feedback")
		if not is_instance_valid(feedback) or not feedback.has_method("inspection"):continue
		var info:Variant=feedback.call("inspection")
		if not info is Dictionary:continue
		for key in ["textNodes","ringNodes","activeTexts","activeRings","active","slots","nodes","capacity","accepted","dropped","recycled"]:
			if info.get(key) is int and info[key]>=0:
				var name: String="fx_"+str(key)
				out[name]=int(out.get(name,0))+info[key]
		if info.get("active") is Array:
			out.fx_active=int(out.get("fx_active",0))+info.active.size()
		var count_info:Variant=info.get("counts")
		if count_info is Dictionary:
			for key in ["accepted","dropped","recycled","stale"]:
				if count_info.get(key) is int and count_info[key]>=0:
					var name: String="fx_"+str(key)
					out[name]=int(out.get(name,0))+count_info[key]
	for key in audio:
		if audio[key] is int and audio[key]>=0:out["audio_"+str(key)]=audio[key]
	for key in ui:
		if ui[key] is int and ui[key]>=0:out["ui_"+str(key)]=ui[key]
	return out
