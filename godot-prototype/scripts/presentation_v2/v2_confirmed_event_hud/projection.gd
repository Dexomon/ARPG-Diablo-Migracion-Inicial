extends RefCounted
const Audit=preload("res://scripts/presentation_v2/v2_runtime_parity_audit/audit.gd")
const Catalog=preload("res://scripts/regional_event_core/event_catalog.gd")
## Only accepts current visit and explicitly visible actor IDs. No coordinates or raw roster.
static func project(snapshot:Dictionary,visit:String,site_visible:bool,near_site:bool,visible_actor_ids:Array)->Dictionary:
	if not site_visible or visit.is_empty() or not Audit.inspect("event",snapshot).compatible or snapshot.visitId!=visit or snapshot.get("version")!="edran-regional-event-1":return {}
	if not snapshot.eventId is String or not snapshot.eventId.ends_with("/clear") or not snapshot.siteName is String:return {}
	var spec:=Catalog.get_event(snapshot.eventId)
	if spec.is_empty() or not snapshot.phaseIndex is int or snapshot.phaseIndex<0 or snapshot.phaseIndex>=spec.phases.size():return {}
	var phase:Dictionary=spec.phases[snapshot.phaseIndex]
	if not snapshot.progress is int or snapshot.progress<0 or snapshot.progress>phase.targetCount or snapshot.targetCount!=phase.targetCount or not snapshot.remainingMs is int or snapshot.remainingMs<0:return {}
	if snapshot.status!="active" and snapshot.remainingMs!=0:return {}
	if snapshot.status=="locked" and not near_site:return {}
	var reason:=""
	if snapshot.status=="failure":
		var receipts=snapshot.get("receipts",[])
		if receipts is Array and not receipts.is_empty() and receipts[-1] is Dictionary:
			var k=receipts[-1].get("kind")
			if k in ["timeout","abandon"]:reason=k
	var marks:Array[String]=[]
	if snapshot.status=="active":
		for id in snapshot.targetIds:
			if not id is String or id.is_empty():return {}
			if id in visible_actor_ids and not id in marks:marks.append(id)
	var caption:String={"locked":"Campamento · investigar","active":"Campamento · en curso","success":"Campamento liberado","failure":"Evento finalizado"}.get(snapshot.status,"")
	if reason=="timeout":caption+=" · tiempo agotado"
	elif reason=="abandon":caption+=" · abandonado"
	return {"visit":visit,"caption":caption,"site":snapshot.siteName,"progress":snapshot.progress,"targetCount":snapshot.targetCount,"clockMs":snapshot.remainingMs if snapshot.status=="active" else null,"visibleTargets":marks,"terminal":snapshot.status in ["success","failure"],"rewardText":"Sin recompensa en este piloto"}
