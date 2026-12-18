extends RefCounted
const Routes = preload("res://scripts/world_v2/endgame_route_variants/variants.gd")
const Adapter = Routes.Adapter

static func project(id: String, quote: Dictionary, access: Array, m: Dictionary, metrics: Array, max_extra: int) -> Dictionary:
	if max_extra<0: return {}
	var comparison := Routes.compare(id,quote,access,m,metrics)
	if comparison.is_empty() or comparison.additionalSteps>max_extra: return {}
	var plan := Adapter.Plans.get_plan(id)
	var zones := access.filter(func(z): return not Adapter.Plans.World.get_region(z).is_empty())
	var c: Dictionary=quote.context
	var options := Adapter.Mods.preview({"act":plan.act,"seed":c.seed,"level":c.level,"difficultyIndex":c.difficultyIndex,
		"allowedTypes":[c.activityType],"accessibleZones":zones,"planId":id,"supportedMetrics":metrics})
	# A single detour supplies at most one inspection. Timing and victory
	# remain external and require actual evidence in the authority.
	var choices := []
	for row in options.get("candidates",[]):
		if row.metric=="inspectedSites" and row.target>1: continue
		if row.metric=="elapsedMs" and (quote.timeLimitMs<=0 or row.target>=quote.timeLimitMs): continue
		if row.metric=="canonicalGuardianWon" and c.activityType=="contract": continue
		choices.append(row)
	if choices.is_empty(): return {}
	var selected: Dictionary=choices[Adapter.Plans._rank(c.seed,id)%choices.size()]
	return {"plan":id,"modifier":selected,"geometryDifficulty":m.difficultyIndex,"combatDifficulty":c.difficultyIndex,
		"directSteps":comparison.direct.size()-1,"optionalSteps":comparison.optional.size()-1,
		"inspection":comparison.inspection,"exit":comparison.exitRoute,"timeLimitMs":comparison.timeLimitMs,"runtimeEnabled":false}
