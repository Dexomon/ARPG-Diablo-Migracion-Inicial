extends SceneTree
const B = preload("res://scripts/world_v2/regional_event_consumability/adapter.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed regional_event_consumability")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var total := 0
	var data := [["rescue","m0"],["defend","f0"],["relic","r0"],["roaming","f1"]]
	for row in data:
		var m := B.Rescue.Objectives.Routes.Fixture.layout(row[1],42,15 if row[1]=="f1" else 1,3)
		var roster := []
		for pack in m.packs:
			for member in pack.members: roster.append(member.id)
		var sites: Array=m.sites.map(func(s):return s.siteId)
		var task := B.propose(row[0],m,sites,"visit",roster,[])
		if task.is_empty() or not _exercise(task,m.level): return false
		total+=1
	print("146B state replays=",total)
	return total==4

func _apply(task: Dictionary, state: Dictionary, auth: Dictionary, kind: String, count: int, now: int) -> Dictionary:
	var id := "e/"+str(state.revision)
	var e := {"id":id,"kind":kind,"phaseId":task.phases[state.phaseIndex].id,"targetId":task.siteId,"count":count,"nowMs":now}
	auth.nowMs=now
	auth.occurrences[id]={"event":e,"eventId":task.eventId,"visitId":task.visitId,"siteId":task.siteId,"occurrenceId":"o/"+id}
	return B.State.apply(state,e,auth)

func _exercise(task: Dictionary, level: int) -> bool:
	var auth := {"level":level,"eventId":task.eventId,"visitId":task.visitId,"siteId":task.siteId,"nowMs":0,"occurrences":{}}
	var initial := B.State.empty(task.eventId,task.visitId,task.siteId)
	var state := _apply(task,initial,auth,"accept",0,0)
	if state.is_empty() or B.State.apply(state,state.receipts[0],auth)!=state: return false
	var invalid := state.duplicate(true)
	invalid.receipts.append(state.receipts[0])
	if not B.view(task,invalid,auth,task.zone,true,[]).is_empty(): return false
	if not B.view(task,state,auth,task.zone,false,[]).is_empty() or not B.view(task,state,auth,"town",true,[]).is_empty(): return false
	var later := auth.duplicate(true)
	var expired := _apply(task,state,later,"timeout",0,state.deadlineMs)
	if B.view(task,expired,later,task.zone,true,[]).get("status")!="failure": return false
	for phase in task.phases:
		state=_apply(task,state,auth,phase.kind,phase.targetCount,state.lastMs+1)
		if state.is_empty(): return false
	var ids: Array=task.get("members",[])
	if task.has("waves"): ids=task.waves[0]+task.waves[1]
	if not ids.is_empty() and not B.view(task,state,auth,task.zone,true,[]).is_empty(): return false
	return B.view(task,state,auth,task.zone,true,ids).get("status")=="success"
