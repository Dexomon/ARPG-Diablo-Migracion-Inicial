extends RefCounted
## Read-only bounded collector: no external telemetry or saves.
const REQUIRED=["frameMs","workMs","memoryBytes","objects","nodes","resources","voices","ambientActive","effects","particles","effectNodes"]
const OPTIONAL=["drawCalls"]
const MAX_SAMPLES:=10000
var _samples:Array[Dictionary]=[]
var _rejected:=0
func record(row:Dictionary)->bool:
	if _samples.size()>=MAX_SAMPLES:
		_rejected+=1
		return false
	for key in REQUIRED+OPTIONAL:
		var value=row.get(key)
		if key in OPTIONAL and value==null: continue
		if not (value is float or value is int) or not is_finite(float(value)) or value<0 or (key not in ["frameMs","workMs"] and not value is int):
			_rejected+=1
			return false
	var copy:Dictionary={}
	for key in REQUIRED+OPTIONAL: copy[key]=row.get(key)
	_samples.append(copy)
	return true
static func percentile(values:Array,p:float)->Variant:
	if values.is_empty() or not is_finite(p) or p<0 or p>1: return null
	var sorted:=values.duplicate()
	sorted.sort()
	return sorted[clampi(ceili(p*sorted.size())-1,0,sorted.size()-1)]
func summary()->Dictionary:
	var out:Dictionary={"samples":_samples.size(),"rejected":_rejected}
	for key in REQUIRED+OPTIONAL:
		var values:Array=[]
		for row in _samples:
			if row[key]!=null: values.append(row[key])
		out[key]={"median":percentile(values,.5),"p95":percentile(values,.95),"p99":percentile(values,.99),"max":percentile(values,1)}
	return out
func rows()->Array[Dictionary]: return _samples.duplicate(true)
func clear()->void:
	_samples.clear()
	_rejected=0
static func capture(frame_ms:float,work_ms:float,audio:Dictionary,vfx:Dictionary,headless:bool,ambient:Dictionary={})->Dictionary:
	return {"frameMs":frame_ms,"workMs":work_ms,
		"memoryBytes":int(Performance.get_monitor(Performance.MEMORY_STATIC)),
		"objects":int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"nodes":int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"resources":int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"voices":audio.get("voices",0),"ambientActive":_ambient_active(ambient),"effects":vfx.get("active",0),"particles":vfx.get("particles",0),"effectNodes":vfx.get("pooledNodes",0),
		"drawCalls":null if headless else int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))}

static func _ambient_active(ambient:Dictionary)->int:
	var count:=0
	for rows in ambient.get("channels",{}).values():
		for row in rows:
			if not String(row.get("id","")).is_empty(): count+=1
	return count
