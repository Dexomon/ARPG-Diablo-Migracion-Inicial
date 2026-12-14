extends RefCounted
## Serialize only inactive regional event records. Live timed events cannot
## be resumed through the hub checkpoint. The canonical event reducer owns
## the transition history, so the decoder never invents progress or rewards.
const Rules=preload("res://scripts/activities/activity_rules.gd")
const Catalog=preload("res://scripts/regional_event_core/event_catalog.gd")
const State=preload("res://scripts/regional_event_core/event_state.gd")
const Sites=preload("res://scripts/open_world_content/catalog.gd")
const Journey=preload("res://scripts/integration/world_v2_journey.gd")
const FORMAT:="edran-v2-regional-events-1"

static func capture(journey:Journey,visits:Dictionary,records:Dictionary,elapsed_ms:int)->Dictionary:
	var payload:Dictionary={"schema":FORMAT,"elapsedMs":elapsed_ms,"records":records.duplicate(true)}
	return payload if not prepare(payload,journey,visits).is_empty() else {}

static func prepare(payload:Dictionary,journey:Journey,visits:Dictionary)->Dictionary:
	if not is_instance_valid(journey) or not Rules.shape(payload,["schema","elapsedMs","records"]) or payload.schema!=FORMAT or not Rules.integer(payload.elapsedMs,0,State.MAX_DEADLINE,true) or not payload.records is Dictionary or payload.records.size()>35:return {}
	var elapsed:=int(payload.elapsedMs)
	var restored:Dictionary={}
	var access:=journey.access_snapshot()
	for zone in payload.records:
		if not zone is String or not visits.has(zone) or not access.regions.has(zone):return {}
		var row=payload.records[zone]
		if not Rules.shape(row,["state","authority"]) or not row.state is Dictionary or not row.authority is Dictionary:return {}
		var state:=_state(row.state)
		var authority:=_authority(row.authority)
		if state.is_empty() or authority.is_empty() or state.status not in ["locked","success","failure"] or authority.nowMs>elapsed or authority.level>access.level:return {}
		var spec:Dictionary={}
		for candidate in Catalog.list_for_zone(zone):
			if candidate.id.ends_with("/clear"):
				spec=candidate
				break
		if spec.is_empty() or state.eventId!=spec.id:return {}
		var layout:=journey.layout_for(zone)
		if layout.is_empty() or state.visitId!="pilot/"+zone+"/"+str(layout.seed):return {}
		var site_id:=""
		for site in layout.sites:
			if Sites.get_site(site.siteId).get("kind")==spec.siteKind:
				site_id=site.siteId
				break
		if site_id.is_empty() or state.siteId!=site_id:return {}
		if not State.validate(state,authority) or authority.occurrences.size()!=state.receipts.size():return {}
		for i in range(state.receipts.size()):
			var event:Dictionary=state.receipts[i]
			if event.id!="event-receipt/"+str(i):return {}
			var occurrence:String=authority.occurrences[event.id].occurrenceId
			match event.kind:
				"accept","inspect":
					if occurrence!=event.kind+"/"+site_id:return {}
				"defeat":
					if event.count!=1 or not occurrence.begins_with("defeat/") or occurrence.trim_prefix("defeat/") not in visits[zone].defeated or occurrence.begins_with("defeat/guardian-v2/"):return {}
				"timeout","abandon":
					if occurrence!=event.kind+"/"+str(i):return {}
				_:return {}
		restored[zone]={"state":state,"authority":authority}
	return {"records":restored,"elapsedMs":elapsed}

static func _event(raw:Variant)->Dictionary:
	if not Rules.shape(raw,["id","kind","phaseId","targetId","count","nowMs"]):return {}
	if not Rules.integer(raw.count,0,16,true) or not Rules.integer(raw.nowMs,0,State.MAX_DEADLINE,true):return {}
	var event:Dictionary=raw.duplicate(true)
	event.count=int(raw.count)
	event.nowMs=int(raw.nowMs)
	return event

static func _state(raw:Dictionary)->Dictionary:
	if not Rules.shape(raw,["version","eventId","visitId","siteId","status","phaseIndex","progress","lastMs","deadlineMs","revision","receipts"]) or not raw.receipts is Array or raw.receipts.size()>State.MAX_RECEIPTS:return {}
	var state:=raw.duplicate(true)
	for key in ["phaseIndex","progress","revision","lastMs","deadlineMs"]:
		if not Rules.integer(raw[key],-1,State.MAX_TIME,true):return {}
		state[key]=int(raw[key])
	var receipts:Array=[]
	for raw_event in raw.receipts:
		var event:=_event(raw_event)
		if event.is_empty():return {}
		receipts.append(event)
	state.receipts=receipts
	return state

static func _authority(raw:Dictionary)->Dictionary:
	if not Rules.shape(raw,["eventId","visitId","siteId","level","nowMs","occurrences"]) or not raw.occurrences is Dictionary or raw.occurrences.size()>State.MAX_RECEIPTS:return {}
	if not Rules.integer(raw.level,1,70,true) or not Rules.integer(raw.nowMs,0,State.MAX_DEADLINE,true):return {}
	var authority:=raw.duplicate(true)
	authority.level=int(raw.level)
	authority.nowMs=int(raw.nowMs)
	for id in raw.occurrences:
		var proof=raw.occurrences[id]
		if not Rules.shape(proof,["event","eventId","visitId","siteId","occurrenceId"]):return {}
		var event:=_event(proof.event)
		if event.is_empty():return {}
		authority.occurrences[id].event=event
	return authority
