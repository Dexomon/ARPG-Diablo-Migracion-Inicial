extends RefCounted
const Plans = preload("res://scripts/world_v2/expedition_content/expedition_catalog.gd")
const Mods = preload("res://scripts/world_v2/activity_mutators/mutators.gd")
const Travel = preload("res://scripts/world_v2/cross_act_travel/cross_act_travel.gd")
const Difficulty = preload("res://scripts/world_v2/regional_difficulty_projection/difficulty_projection.gd")

## Use an existing eligible context and the frozen first field. All remaining
## transitions need physical Travel.edge checks by A at the time of contact.
static func project(plan_id: String, quote: Dictionary, access: Array, field: Dictionary, metrics: Array) -> Dictionary:
	var plan := Plans.get_plan(plan_id)
	if plan.is_empty() or not quote.get("context") is Dictionary or not Travel._valid_access(access): return {}
	var c: Dictionary=quote.context
	if Plans.Activities.entry_quote(c)!=quote or c.activityType!=plan.activityType: return {}
	var hub := "hub/act-"+str(plan.act)
	if field.get("zoneId")!=plan.route.front() or field.get("seed")!=c.seed: return {}
	var combat := Difficulty.request(field,c.level,c.difficultyIndex)
	if combat.is_empty(): return {}
	var zones := []
	for zone in access:
		if not Plans.World.get_region(zone).is_empty(): zones.append(zone)
	var mutators := Mods.preview({"act":plan.act,"seed":c.seed,"level":c.level,"difficultyIndex":c.difficultyIndex,
		"allowedTypes":[c.activityType],"accessibleZones":zones,"planId":plan.id,"supportedMetrics":metrics})
	if mutators.is_empty(): return {}
	var nodes: Array=[hub]+plan.route+plan.returnRoute.slice(1)+[hub]
	var legs := []
	for i in range(1,nodes.size()):
		var start: String=nodes[i-1]
		var end: String=nodes[i]
		if not Travel._allowed(start,c.level,access,false) or not Travel._allowed(end,c.level,access,false): return {}
		var gate := Plans.World.gate(start,end)
		if gate.is_empty() or Plans.World.gate(end,start).get("id")!=gate.returnGateId: return {}
		legs.append(gate)
	return {"planId":plan.id,"hub":hub,"destination":plan.guardianZone,"returnZone":nodes.back(),"legs":legs,
		"combat":combat,"mutators":mutators,"requiresAuthority":true,"travelAllowed":false,"runtimeEnabled":false}
