extends RefCounted
## Observer for actual Expedition/CombatPreview, not a scene driver.
const SCOPE_FIELDS := ["_view","_population","_dungeon","_dungeon_map","_hub_art"]
static func snapshot(host:Object)->Dictionary:
	var refs:Dictionary={}
	if not is_instance_valid(host):return refs
	for key in SCOPE_FIELDS:
		var node:Variant=host.get(key)
		if is_instance_valid(node) and node is Node:
			refs[key]={"id":node.get_instance_id(),"ref":weakref(node)}
	return refs

static func retired(before:Dictionary,after:Dictionary)->Array[WeakRef]:
	var result:Array[WeakRef]=[]
	var seen:={}
	for key in before:
		var row:Dictionary=before[key]
		if after.get(key,{}).get("id")==row.id or seen.has(row.id):continue
		seen[row.id]=true
		var ref: Variant=row.get("ref")
		if ref is WeakRef:result.append(ref)
	return result

static func unreleased(refs:Array[WeakRef])->int:
	var count:=0
	for ref in refs:
		if ref.get_ref()!=null:count+=1
	return count

static func _count(signal_owner:Object,signal_name:StringName,host:Object,method:StringName)->int:
	if not is_instance_valid(signal_owner) or not signal_owner.has_signal(signal_name):return 0
	var count:=0
	for row in signal_owner.get_signal_connection_list(signal_name):
		var c:Callable=row.callable
		if c.get_object()==host and c.get_method()==method:count+=1
	return count

static func inspect(host:Object,scope:String)->Dictionary:
	var issues:Array[String]=[]
	if not is_instance_valid(host):return {"issues":["host absent"],"scope":scope}
	var view:Variant=host.get("_view")
	var pop:Variant=host.get("_population")
	var dungeon:Variant=host.get("_dungeon")
	var map:Variant=host.get("_map")
	var dmap:Variant=host.get("_dungeon_map")
	var progress:Variant=host.get("_rift_progress")
	var current:Variant=dungeon if scope in ["dungeon","rift"] else pop
	if scope in ["hub","field"]:
		if not is_instance_valid(view) or not is_instance_valid(pop) or is_instance_valid(dungeon) or is_instance_valid(dmap):issues.append("region ownership")
		if is_instance_valid(map) and not map.visible:issues.append("region map hidden")
		if is_instance_valid(progress) and progress.visible:issues.append("stale rift progress")
		if is_instance_valid(pop) and pop.has_method("inspection") and pop.inspection().get("balanced")!=true:issues.append("population unbalanced")
	elif scope in ["dungeon","rift"]:
		if is_instance_valid(view) or is_instance_valid(pop) or not is_instance_valid(dungeon) or not is_instance_valid(dmap):issues.append("nested ownership")
		if is_instance_valid(map) and map.visible:issues.append("region map visible in nested")
	else:return {"issues":["unknown scope"],"scope":scope}
	# C attaches additional observers; audit only A's exact authority receivers.
	if _count(current,&"defeat_recorded",host,&"_record_contract_defeat")!=1:issues.append("defeat receiver cardinality")
	if _count(current,&"reward_confirmed",host,&"_record_reward")!=1:issues.append("reward receiver cardinality")
	return {"issues":issues,"scope":scope,"globalNodes":Performance.get_monitor(Performance.OBJECT_NODE_COUNT),"globalResources":Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT),"memoryLeakCertified":false}

## Invoke immediately after the host's _stage_changed reset, before
## rendering/ticking the new stage. Does not call reset or clear twice.
static func stage_reset(host:Object)->Dictionary:
	var issues:Array[String]=[]
	var unknown:Array[String]=[]
	var hud:Variant=host.get("_display") if is_instance_valid(host) else null
	var audio:Variant=host.get("_feedback") if is_instance_valid(host) else null
	if is_instance_valid(hud):
		for key in ["foe","warning","station","objective"]:
			var value:Variant=hud.get(key)
			if not value is Dictionary:unknown.append("hud."+key)
			elif not value.is_empty():issues.append("stale "+key)
	else:unknown.append("hud")
	if is_instance_valid(audio):
		for pair in [["sfx","voices"],["effects","active"]]:
			var manager:Variant=audio.get(pair[0])
			if not is_instance_valid(manager) or not manager.has_method("inspection"):
				unknown.append(pair[0])
				continue
			var info:Variant=manager.call("inspection")
			if not info is Dictionary or not info.get(pair[1]) is int:unknown.append(pair[0]+"."+pair[1])
			elif info[pair[1]]!=0:issues.append("stale "+pair[0])
	else:unknown.append("feedback")
	return {"issues":issues,"unknown":unknown}
