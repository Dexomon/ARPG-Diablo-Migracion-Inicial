extends RefCounted
## Opt-in, bounded process-frame interval collector. No telemetry or disk writes.
const CAP:=6000
var _enabled:=false
var _last_usec:=0
var _warm_left:=0
var _limit:=0
var _samples:Array[Dictionary]=[]
var _scenario:=""
var _completed:=false
static func summarize(values:Array)->Dictionary:
	if values.is_empty() or values.size()>CAP:return {}
	var sorted:Array[float]=[]
	var total:=0.0
	for v in values:
		if not (v is int or v is float) or not is_finite(float(v)) or v<0:return {}
		sorted.append(float(v))
		total+=float(v)
	if not is_finite(total):return {}
	sorted.sort()
	var n:=sorted.size()
	return {"count":n,"min":sorted[0],"p50":sorted[ceili(n*.5)-1],"p95":sorted[ceili(n*.95)-1],"p99":sorted[ceili(n*.99)-1],"max":sorted[-1],"mean":total/n}
func begin(opt_in:bool,scenario:String,warm_frames:int=20,limit:int=120)->bool:
	if not opt_in or _enabled or scenario not in ["empty","32","64","128","256","custom-preview"] or warm_frames<0 or warm_frames>600 or limit<1 or limit>CAP:return false
	_samples.clear()
	_scenario=scenario
	_limit=limit
	_warm_left=warm_frames
	_last_usec=0
	_completed=false
	_enabled=true
	return true
# Invoke exactly once per process_frame from an isolated preview scene.
func observe()->bool:
	if not _enabled:return false
	var now:=Time.get_ticks_usec()
	if _last_usec==0:
		_last_usec=now
		return true
	var elapsed:=now-_last_usec
	_last_usec=now
	if elapsed<0:
		_enabled=false
		return false
	if _warm_left>0:
		_warm_left-=1
		return true
	_samples.append({"frameMs":float(elapsed)/1000.0,"nodes":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),"resources":int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),"objects":int(Performance.get_monitor(Performance.OBJECT_COUNT)),"staticMemoryBytes":int(Performance.get_monitor(Performance.MEMORY_STATIC))})
	if _samples.size()>=_limit:
		_completed=true
		_enabled=false
	return true
func active()->bool:return _enabled
func stop()->void:
	_enabled=false
func report()->Dictionary:
	if _scenario.is_empty():return {}
	var stats:={}
	for key in ["frameMs","nodes","resources","objects","staticMemoryBytes"]:
		stats[key]=summarize(_samples.map(func(r):return r[key]))
	return {"schema":"edran-frame-pacing-1","scenario":_scenario,"engineVersion":Engine.get_version_info().get("string","unknown"),"displayServer":DisplayServer.get_name(),"headless":DisplayServer.get_name()=="headless","renderer":RenderingServer.get_current_rendering_method(),"warmRemaining":_warm_left,"requestedSamples":_limit,"completed":_completed,"sampleCount":_samples.size(),"statistics":stats,"samples":_samples.duplicate(true),"gpuFrameMs":null,"fpsCertified":false,"scope":"process-frame intervals, includes scheduling/vsync/collector overhead; not GPU timing"}
func clear()->void:
	stop()
	_samples.clear()
	_scenario=""
	_completed=false
	_last_usec=0
	_limit=0
	_warm_left=0
