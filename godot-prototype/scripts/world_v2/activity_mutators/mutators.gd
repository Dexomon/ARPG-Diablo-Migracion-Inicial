extends RefCounted
const Data = preload("mutator_data.gd")
const Expedition = preload("res://scripts/world_v2/expedition_content/expedition_catalog.gd")
const Activity = preload("res://scripts/activities/activity_catalog.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
const METRICS := ["inspectedSites","routeOrder","reported","returned","canonicalGuardianWon","elapsedMs"]
const KEYS := ["act","seed","level","difficultyIndex","allowedTypes","accessibleZones","planId","supportedMetrics"]

static func _metric_value(metric: String, value: Variant) -> bool:
	if metric == "inspectedSites":
		return Rules.integer(value, 0, 2)
	if metric == "elapsedMs":
		return Rules.integer(value, 0, Rules.MAX_SAFE)
	return metric in METRICS and typeof(value) == TYPE_BOOL

static func _unique_strings(items: Variant, limit: int, domain: Array = []) -> bool:
	if typeof(items) != TYPE_ARRAY or items.size() > limit:
		return false
	var seen := {}
	for item in items:
		if typeof(item) != TYPE_STRING or item.is_empty() or item.length() > 80 or seen.has(item):
			return false
		if not domain.is_empty() and item not in domain:
			return false
		seen[item] = true
	return true

static func validate_catalog() -> bool:
	var ids := {}
	var counts := {"contract":0,"rift":0,"extreme_rift":0}
	for row in Data.DATA:
		if ids.has(row.id) or Activity.get_type(row.activityType).is_empty():
			return false
		if row.metric not in METRICS or not _metric_value(row.metric,row.target):
			return false
		if not Rules.integer(row.minDifficulty,0,23) or row.title.is_empty():
			return false
		if row.metric == "elapsedMs":
			if row.activityType != "extreme_rift" or row.op != "lte" or row.target >= Activity.EXTREME_LIMIT_MS or row.target <= 0:
				return false
		elif row.metric == "inspectedSites":
			if row.op != "gte" or row.target < 1:
				return false
		elif row.op != "eq" or row.target != true:
			return false
		if row.metric == "canonicalGuardianWon" and row.activityType == "contract":
			return false
		ids[row.id] = true
		counts[row.activityType] += 1
	return ids.size() == 15 and counts.values() == [5,5,5]

static func _valid_context(context: Dictionary) -> bool:
	if not Rules.shape(context, KEYS):
		return false
	if not Rules.integer(context.act,1,4) or not Rules.integer(context.seed,0,Rules.MAX_SEED):
		return false
	if not Rules.integer(context.level,1,70) or not Rules.integer(context.difficultyIndex,0,23):
		return false
	if context.level < 70 and context.difficultyIndex > 3:
		return false
	if not Rules.ascii_id(context.planId,80):
		return false
	if not _unique_strings(context.allowedTypes,3,["contract","rift","extreme_rift"]):
		return false
	if not _unique_strings(context.accessibleZones,35) or not _unique_strings(context.supportedMetrics,6,METRICS):
		return false
	return true

## Eligibility, access and observation capabilities are supplied by A.
## This does not issue an entry quote, start an activity or change its timer.
static func preview(context: Dictionary) -> Dictionary:
	if not _valid_context(context):
		return {}
	var plan := {}
	for candidate in Expedition.list_candidates(context.act,context.seed,context.level,context.allowedTypes,context.accessibleZones):
		if candidate.id == context.planId:
			plan = candidate
			break
	if plan.is_empty() or (plan.activityType == "extreme_rift" and context.difficultyIndex < 3):
		return {}
	var candidates: Array[Dictionary] = []
	for row in Data.DATA:
		if row.activityType == plan.activityType and row.minDifficulty <= context.difficultyIndex and row.metric in context.supportedMetrics:
			candidates.append(row.duplicate(true))
	var selected := {}
	if not candidates.is_empty():
		var rank: int = (context.seed * 1664525 + 1013904223 + context.act * 97 + context.difficultyIndex * 31) & 4294967295
		selected = candidates[rank % candidates.size()].duplicate(true)
	return {"version":"edran-mutator-preview-1","planId":plan.id,"activityType":plan.activityType,
		"candidates":candidates,"selected":selected,"requiresAuthority":true,"runtimeEnabled":false}

## One stateless observation of the selected OPTIONAL descriptor.
## A supplies actual observations; this is neither an activity result nor a claim.
static func simulate(context: Dictionary, observation: Dictionary) -> Dictionary:
	var view := preview(context)
	if view.is_empty() or view.selected.is_empty():
		return {}
	if not Rules.shape(observation,["metric","value","canonicalCompleted"]):
		return {}
	var row: Dictionary = view.selected
	if observation.metric != row.metric or typeof(observation.canonicalCompleted) != TYPE_BOOL:
		return {}
	if not _metric_value(row.metric,observation.value):
		return {}
	var met := false
	match row.op:
		"gte": met = observation.value >= row.target
		"lte": met = observation.value <= row.target
		"eq": met = observation.value == row.target
	var status := "pending"
	if observation.canonicalCompleted:
		status = "met" if met else "not_met"
	return {"version":"edran-mutator-observation-1","mutatorId":row.id,
		"assessment":status,"simulationOnly":true,"runtimeEnabled":false}
