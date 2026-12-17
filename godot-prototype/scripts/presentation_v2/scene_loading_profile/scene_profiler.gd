extends RefCounted
## Timed synchronous boundaries: no GPU/import timings fabricated.
const STAGES:=["resource_load","instantiate","attach_ready","region_load","activate","first_action","teardown"]
const MAX_SAMPLES:=64
var _rows:Array[Dictionary]=[]
var _scope:Dictionary={}
var _events:Dictionary={}

func start(scope:Dictionary,args:PackedStringArray)->bool:
	if "--no-save" not in args or not scope.get("zone") is String or scope.zone.is_empty() or not scope.get("seed") is int:return false
	_scope=scope.duplicate(true)
	_events={}
	return true

func measure(stage:String,action:Callable)->Variant:
	if _scope.is_empty() or stage not in STAGES or not action.is_valid() or _events.has(stage):return null
	var before:=Time.get_ticks_usec()
	var answer:Variant=action.call()
	_events[stage]={"usec":Time.get_ticks_usec()-before,"returnedFalse":answer is bool and not answer}
	return answer

static func census(node:Node)->Dictionary:
	var result:={"nodes":0,"meshInstances":0,"multiMeshes":0,"label3D":0,"audioPlayers":0,"controls":0,"particles":0}
	if not is_instance_valid(node):return result
	var pending:Array[Node]=[node]
	while not pending.is_empty():
		var n:Node=pending.pop_back()
		result.nodes+=1
		if n is MeshInstance3D:result.meshInstances+=1
		if n is MultiMeshInstance3D:result.multiMeshes+=1
		if n is Label3D:result.label3D+=1
		if n is AudioStreamPlayer or n is AudioStreamPlayer3D:result.audioPlayers+=1
		if n is Control:result.controls+=1
		if n is GPUParticles3D or n is CPUParticles3D:result.particles+=1
		for child in n.get_children():pending.append(child)
	return result

func finish(counts:Dictionary={}, extra:Dictionary={})->bool:
	if _scope.is_empty() or _events.is_empty() or _rows.size()>=MAX_SAMPLES:return false
	_rows.append({"scope":_scope.duplicate(true),"stages":_events.duplicate(true),"counts":counts.duplicate(true),"extra":extra.duplicate(true),"globalResources":Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)})
	_scope={}
	_events={}
	return true

func report()->Dictionary:
	var zones:={}
	for row in _rows:
		var zone:String=row.scope.zone
		if not zones.has(zone):zones[zone]={}
		for stage in row.stages:
			if row.stages[stage].returnedFalse:continue
			if not zones[zone].has(stage):zones[zone][stage]=[]
			zones[zone][stage].append(row.stages[stage].usec)
	for zone in zones:
		for stage in zones[zone]:
			var values:Array=zones[zone][stage]
			values.sort()
			var n:=values.size()
			zones[zone][stage]={"count":n,"p50Usec":values[ceili(n*.5)-1],"p95Usec":values[ceili(n*.95)-1],"maxUsec":values[-1]}
	return {"scope":"already-imported resources; synchronous CPU wall only","display":DisplayServer.get_name(),"engine":Engine.get_version_info().string,"cpu":OS.get_processor_name(),"os":OS.get_name(),"gpuMeasured":false,"importMeasured":false,"rows":_rows.duplicate(true),"byZone":zones}
