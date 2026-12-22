extends RefCounted
const Endgame = preload("res://scripts/endgame_core/endgame_state.gd")
const Campaign = preload("res://scripts/campaign_core/campaign_catalog.gd")
const SOURCE := "res://scripts/world_v2/season_objective_compatibility_browser.json"

static func audit(source: Dictionary) -> Dictionary:
	var remaining := {}
	for id in source.ids:
		if remaining.has(id): return {}
		remaining[id]=true
	if source.spt.size()!=Endgame.Catalog.SEASON_THRESHOLDS.size(): return {}
	var rows := {}
	var seasons := 0
	for row in Endgame.Catalog.list_objectives():
		if rows.has(row.id): return {}
		var kind := "pilot"
		if row.kind=="season_score":
			if row.threshold!=source.spt[seasons]*100: return {}
			kind="SPT"
			seasons+=1
		elif row.source.contains(":ACH"):
			if not remaining.erase(row.id): return {}
			kind="ACH"
		if row.kind in ["activity","rift_tier"] and Endgame.Activities.get_type(row.target).is_empty(): return {}
		if row.kind=="campaign" and row.threshold>Campaign.list_acts().size(): return {}
		rows[row.id]={"source":kind,"requiresEvidence":row.kind,"target":row.target,"threshold":row.threshold}
	return {"references":rows,"browserOnly":remaining.keys(),"seasonTiers":seasons,"runtimeEnabled":false}

# Structural check only. A must authenticate event provenance and period.
static func evidence(events: Array) -> bool:
	var seen := {}
	var acts := {}
	for e in events:
		if not Endgame._event(e) or seen.has(e.id) or e.kind not in ["campaign","activity"]: return false
		seen[e.id]=true
		if e.kind=="campaign":
			if acts.has(e.target): return false
			acts[e.target]=true
	return true
