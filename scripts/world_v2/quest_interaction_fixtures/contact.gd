extends RefCounted
const Chapters = preload("res://scripts/world_v2/campaign_chain_catalog/campaign.gd")
const Session = preload("res://scripts/integration/campaign/campaign_session.gd")
const Paths = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")

# Candidate chapters are distinct from the objectives of CampaignSession.
static func inspect(confirmed: Array, journal: Dictionary, zone: String, position: Vector2i, anchors: Dictionary, blocked: Array) -> Dictionary:
	var next := Chapters.resume(confirmed)
	if next.is_empty() or next.next.is_empty() or not journal.get("quests") is Array: return {}
	var task: Dictionary=next.next
	if task.zone!=zone or journal.get("chapterId")!=task.act or not anchors.has(task.target): return {}
	if task.target in blocked or not anchors[task.target] is Vector2i or position.distance_squared_to(anchors[task.target])>1: return {}
	var active := ""
	for q in journal.quests:
		if q.id==task.id: return {}
		if q.status=="active":
			if not active.is_empty(): return {}
			active=q.id
	if active.is_empty(): return {}
	var action := "inspect" if task.kind=="inspect" else ("verify_defeat" if task.kind=="guardian" else "talk")
	return {"task":task.id,"action":action,"activeCampaignId":active,"requiresConfirmation":true,"runtimeEnabled":false}
