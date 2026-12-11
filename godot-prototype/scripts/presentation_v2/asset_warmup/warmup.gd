extends RefCounted
## Source-byte/count budget, never a VRAM/RAM estimate. Caller owns safe transitions.
const ROOT="res://assets/edran_asset_warmup_v2/"
const PROFILES=["low","standard","high"]
const ENVS=["open","sheltered","settlement","depths"]
var _data:Dictionary={}
var _refs:Dictionary={}
var _queue:Array[String]=[]
var _missing:Array[String]=[]
var _plan:Dictionary={}
var _metrics:Array[Dictionary]=[]
var _visit:=""
func _init()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-warmup-plan-1": _data=raw
func _want(want:Dictionary,path:String,priority:int)->void:
	if _data.resources.has(path): want[path]=maxi(int(want.get(path,-1)),priority)
func plan(s:Dictionary)->Dictionary:
	if _data.is_empty() or s.get("confirmed")!=true or not s.get("visitId") is String or s.visitId.is_empty() or s.visitId.length()>128 or s.get("profile") not in PROFILES or not _data.terrain.has(s.get("biome")) or s.get("environment") not in ENVS or not s.get("actors") is Array or s.actors.size()>256: return {}
	var profile:Dictionary=_data.profiles[s.profile]
	var want:Dictionary={}
	for a in s.actors:
		if not a is Dictionary or not a.get("creatureId") is String or not _data.actors.has(a.creatureId) or not a.get("lod") is int or a.lod not in [0,1]: return {}
		var r:Dictionary=_data.actors[a.creatureId]
		if r.biome!=s.biome: return {}
		_want(want,r.lods[a.lod],5 if r.boss else 3)
	if s.profile!="low":
		for path in _data.terrain[s.biome]: _want(want,path,4)
	_want(want,_data.ambience[s.biome+"_"+s.environment],4)
	for path in _data.shared: _want(want,path,1)
	var paths:Array=want.keys()
	paths.sort_custom(func(a,b): return want[a]>want[b] if want[a]!=want[b] else String(a)<String(b))
	var bytes:=0
	var selected:Array[String]=[]
	var omitted:Array[String]=[]
	for path in paths:
		var size:=int(_data.resources[path].sourceBytes)
		if selected.size()>=int(profile.count) or bytes+size>int(profile.bytes):
			omitted.append(path)
			continue
		selected.append(path)
		bytes+=size
	return {"visitId":s.visitId,"profile":s.profile,"paths":selected,"omitted":omitted,"sourceBytes":bytes,"maxSourceBytes":int(profile.bytes),"maxCount":int(profile.count),"step":int(profile.step)}
func begin(s:Dictionary,safe_transition:bool)->bool:
	if not safe_transition: return false
	var p:=plan(s)
	if p.is_empty(): return false
	# Retain only refs also selected for this visit. Never accumulate across acts.
	for path in _refs.keys():
		if path not in p.paths: _refs.erase(path)
	_queue.clear()
	_missing.clear()
	_metrics.clear()
	_plan=p
	_visit=p.visitId
	for path in p.paths:
		if not _refs.has(path): _queue.append(path)
	return true
func step(visit_id:String,safe_transition:bool)->Dictionary:
	if not safe_transition or _plan.is_empty() or visit_id!=_visit: return {}
	var count:=mini(int(_plan.step),_queue.size())
	for i in range(count):
		var path:String=_queue.pop_front()
		var kind:String=_data.resources[path].type
		var start:=Time.get_ticks_usec()
		var resource:Resource=ResourceLoader.load(path,kind,ResourceLoader.CACHE_MODE_REUSE) if ResourceLoader.exists(path,kind) else null
		var elapsed:=Time.get_ticks_usec()-start
		_metrics.append({"path":path,"loadUsec":elapsed,"ok":resource!=null})
		if resource==null: _missing.append(path)
		else: _refs[path]=resource
	return inspection()
func resolve(path:String,visit_id:String)->Resource:
	if visit_id!=_visit: return null
	return _refs.get(path)
func inspection()->Dictionary:
	return {"plan":_plan.duplicate(true),"pending":_queue.size(),"retained":_refs.size(),"missing":_missing.duplicate(),"loads":_metrics.duplicate(true),"timingMeasuredInEngine":not _metrics.is_empty(),"memoryBytes":null,"gpuBytes":null}
func clear()->void:
	_refs.clear()
	_queue.clear()
	_missing.clear()
	_metrics.clear()
	_plan.clear()
	_visit=""
