extends RefCounted
const Season = preload("res://scripts/world_v2/season_objective_compatibility/crosswalk.gd")
const Pool = preload("res://scripts/world_v2/adventure_contract_pool/pool.gd")
const Manifest = preload("res://scripts/world_v2/regional_content_import_manifest/groups.gd")

# Scripted QA itinerary. Levels are observations, never awarded here.
static func review(levels: Array, acts: Array, quotes: Array, completed: Array) -> Dictionary:
	if levels.size()!=70 or acts.size()!=5 or quotes.size()!=2 or completed.size()!=2: return {}
	if not Season.evidence(acts+completed): return {}
	var steps := []
	for i in 70:
		if not Pool.Board.Rules.integer(levels[i],i+1,i+1): return {}
		var act := int(i/14.0)
		var meta := Season.Campaign.act(act)
		if i%14==0: steps.append({"level":i+1,"enter":meta.entryZone,"check":"access_and_return"})
		if i%14==13:
			if acts[act].kind!="campaign" or acts[act].target!=meta.entryZone: return {}
			steps.append({"level":i+1,"evidence":acts[act].id,"check":"confirmed_act"})
	var runs := {}
	for i in 2:
		var name: String=["contract","rift"][i]
		var q: Variant=quotes[i]
		if not q is Dictionary or not q.get("context") is Dictionary: return {}
		var c: Dictionary=q.context
		if Pool.Adapter.Plans.Activities.entry_quote(c)!=q or c.activityType!=name or c.level!=levels.back() or runs.has(c.runId): return {}
		if completed[i].kind!="activity" or completed[i].target!=name: return {}
		runs[c.runId]=true
		steps.append({"level":70,"check":name,"entry":q.receiptId,"evidence":completed[i].id})
	return {"steps":steps,"runtimeEnabled":false,"visualAcceptance":false}
