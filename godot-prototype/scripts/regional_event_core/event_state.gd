extends RefCounted
const Catalog:=preload("event_catalog.gd")
const Sites:=preload("res://scripts/open_world_content/catalog.gd")
const Exact:=preload("res://scripts/open_world_content/planner.gd")
const VERSION:="edran-regional-event-1"
const MAX_RECEIPTS:=128
const MAX_TIME:=9007199254740991
const MAX_DEADLINE:=MAX_TIME-120000
static func empty(event_id:String,visit_id:String,site_id:String)->Dictionary:
	if not _id(visit_id,80):
		return {}
	var spec:=Catalog.get_event(event_id)
	var site:=Sites.get_site(site_id)
	if spec.is_empty() or site.is_empty() or site.zoneId not in spec.zoneIds or site.kind!=spec.siteKind:
		return {}
	return {"version":VERSION,"eventId":event_id,"visitId":visit_id,"siteId":site_id,
		"status":"locked","phaseIndex":0,"progress":0,"lastMs":-1,"deadlineMs":-1,
		"revision":0,"receipts":[]}
static func apply(state:Dictionary,event:Dictionary,authority:Dictionary)->Dictionary:
	var replay:=_replay(state,authority)
	if replay.is_empty() or not _event(event) or not _proof(event,authority,replay.state):
		return {}
	if replay.ids.has(event.id):
		return replay.state if Exact.exact(event,replay.ids[event.id]) else {}
	if event.nowMs!=authority.nowMs or state.revision>=MAX_RECEIPTS or replay.occurrences.has(authority.occurrences[event.id].occurrenceId):
		return {}
	var next:Dictionary=replay.state
	if not _transition(next,event,replay.spec,authority.level):
		return {}
	return next
static func validate(state:Dictionary,authority:Dictionary)->bool:
	return not _replay(state,authority).is_empty()
static func _replay(state:Dictionary,a:Dictionary)->Dictionary:
	if not _shape(state,["version","eventId","visitId","siteId","status","phaseIndex","progress","lastMs","deadlineMs","revision","receipts"]):
		return {}
	if state.get("version")!=VERSION or not _id(state.eventId,64) or not _id(state.visitId,80) or not _id(state.siteId,64):
		return {}
	if not _int(state.revision,0,MAX_RECEIPTS) or typeof(state.receipts)!=TYPE_ARRAY or state.receipts.size()!=state.revision:
		return {}
	if not _shape(a,["eventId","visitId","siteId","level","nowMs","occurrences"]) or not _int(a.level,1,70) or not _int(a.nowMs,0,MAX_DEADLINE) or typeof(a.occurrences)!=TYPE_DICTIONARY or a.occurrences.size()>MAX_RECEIPTS+1:
		return {}
	for k in ["eventId","visitId","siteId"]:
		if typeof(a[k])!=TYPE_STRING or a[k]!=state[k]:
			return {}
	var next:=empty(state.eventId,state.visitId,state.siteId)
	if next.is_empty():
		return {}
	var spec:=Catalog.get_event(state.eventId)
	var ids:={}
	var occurrences:={}
	for event in state.receipts:
		if not _event(event) or ids.has(event.id) or not _proof(event,a,next):
			return {}
		var proof:Dictionary=a.occurrences[event.id]
		if occurrences.has(proof.occurrenceId) or not _transition(next,event,spec,a.level):
			return {}
		ids[event.id]=event
		occurrences[proof.occurrenceId]=true
	if not Exact.exact(state,next):
		return {}
	return {"state":next,"spec":spec,"ids":ids,"occurrences":occurrences}
static func _event(e:Variant)->bool:
	if not _shape(e,["id","kind","phaseId","targetId","count","nowMs"]):
		return false
	return _id(e.id,128) and _id(e.kind,24) and _id(e.phaseId,24) and _id(e.targetId,64) and _int(e.count,0,16) and _int(e.nowMs,0,MAX_DEADLINE)
static func _proof(e:Dictionary,a:Dictionary,s:Dictionary)->bool:
	var p:Variant=a.occurrences.get(e.id)
	if not _shape(p,["event","eventId","visitId","siteId","occurrenceId"]) or not _id(p.occurrenceId,128) or not _event(p.event) or not Exact.exact(p.event,e):
		return false
	for key in ["eventId","visitId","siteId"]:
		if typeof(p[key])!=TYPE_STRING or p[key]!=s[key]:
			return false
	return e.nowMs<=a.nowMs and e.targetId==s.siteId
static func _transition(s:Dictionary,e:Dictionary,spec:Dictionary,level:int)->bool:
	if s.status in ["success","failure"] or e.nowMs<s.lastMs or s.revision>=MAX_RECEIPTS:
		return false
	var phase:Dictionary=spec.phases[s.phaseIndex]
	if e.phaseId!=phase.id:
		return false
	if s.status=="locked":
		if e.kind=="abandon" and e.count==0:
			s.status="failure"
		elif e.kind=="accept" and e.count==0 and level>=spec.minLevel:
			s.status="active"
			s.deadlineMs=e.nowMs+phase.timeoutSeconds*1000
		else:
			return false
	elif e.kind=="abandon" or e.kind=="timeout":
		if e.count!=0 or (e.kind=="timeout" and e.nowMs<s.deadlineMs):
			return false
		s.status="failure"
		s.deadlineMs=-1
	else:
		if e.nowMs>=s.deadlineMs or e.kind!=phase.kind or e.count<1 or s.progress+e.count>phase.targetCount:
			return false
		s.progress+=e.count
		if s.progress==phase.targetCount:
			if s.phaseIndex==spec.phases.size()-1:
				s.status="success"
				s.deadlineMs=-1
			else:
				s.phaseIndex+=1
				s.progress=0
				s.deadlineMs=e.nowMs+int(spec.phases[s.phaseIndex].timeoutSeconds)*1000
	s.lastMs=e.nowMs
	s.receipts.append(e.duplicate(true))
	s.revision+=1
	return true
static func _shape(v:Variant,keys:Array)->bool:
	if typeof(v)!=TYPE_DICTIONARY or v.size()!=keys.size():
		return false
	for k in v:
		if typeof(k)!=TYPE_STRING or k not in keys:
			return false
	return true
static func _int(v:Variant,low:int,high:int)->bool:
	return typeof(v)==TYPE_INT and v>=low and v<=high
static func _id(v:Variant,limit:int)->bool:
	if typeof(v)!=TYPE_STRING or v.length()<1 or v.length()>limit:
		return false
	for c in v:
		if c not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:_/-":
			return false
	return true
