extends RefCounted
const Board = preload("res://scripts/activities/contract_catalog.gd")
const Adapter = preload("res://scripts/world_v2/endgame_region_adapter/adapter.gd")
const Objectives = preload("res://scripts/world_v2/regional_objective_variants/objectives.gd")

# Return references only. The board still owns the original offer and goal.
static func project(act: int, quote: Dictionary, board: String, offers: Array, available: Array, excluded: Array) -> Array:
	var c: Variant=quote.get("context")
	if not c is Dictionary or Adapter.Plans.Activities.entry_quote(c)!=quote or c.activityType!="contract": return []
	var tasks := Objectives.catalog(act)
	if tasks.size()!=5 or c.level<act*14+1 or not Board.validate_offers(offers,c.seed,board,c.level): return []
	var result := []
	var used := {}
	for i in 5:
		var row: Dictionary=offers[i]
		var task: Dictionary=tasks[i]
		if used.has(row.id) or row.id in excluded or task.id not in available: continue
		used[row.id]=true
		result.append({"offerId":row.id,"objectiveRef":task.id,"region":task.zone,"hub":task.hub,
			"originalGoal":row.goal,"target":row.target,"optionalBrief":task.brief,"runtimeEnabled":false})
	return result
