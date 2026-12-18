extends RefCounted
const Rescue = preload("res://scripts/world_v2/regional_rescue_events/rescue.gd")
const TRAILS := ["Huellas bajo la hojarasca","Rastro de sal negra","El paso del carámbano","Patrulla del dique","Pisadas en el cristal"]

static func project(m: Dictionary, sites: Array, visit: String, eligible: Array) -> Dictionary:
	var task := Rescue.base(m,"roaming","site/"+m.zoneId+"/tower",sites,visit)
	if task.is_empty(): return {}
	task["trail"]=TRAILS[task.act]
	task["requiresEliteEvidence"]=true
	for pack in m.packs:
		var elite := ""
		var escort := []
		for member in pack.members:
			if member.id not in eligible: continue
			if member.archetype=="élite" and elite=="": elite=member.id
			elif member.archetype in ["normal","frágil","resistente"] and member.id not in escort: escort.append(member.id)
		var goal: int=task.phases[1].targetCount
		if elite.is_empty() or escort.size()<goal-1: continue
		task["members"]=[elite]+escort.slice(0,goal-1)
		task["pack"]=pack.id
		task["available"]=true
		return task
	# Forest generation in V2 has no elite slot. Do not upgrade a normal
	# member or import an unrelated campaign encounter to fill the gap.
	return {"available":false,"reason":"no_eligible_group","trail":task.trail,"runtimeEnabled":false}

# The regional event only counts defeats. A checks the actual victims.
static func result(task: Dictionary, state: Dictionary, authority: Dictionary, confirmed_defeats: Array) -> Dictionary:
	if not task.get("available",false): return {}
	var status := Rescue.observe(task,state,authority)
	if status.get("status")!="success" or not task.has("members"): return {}
	for id in task.members:
		if confirmed_defeats.count(id)!=1: return {}
	return status
