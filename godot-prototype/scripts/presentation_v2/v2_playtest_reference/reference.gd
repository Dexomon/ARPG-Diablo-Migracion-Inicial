extends RefCounted
## Observer only. Does not invoke pilot actions or read campaign state.
static func report(view: Dictionary, population: Dictionary) -> Dictionary:
	var issues: Array[String] = []
	if view.get("built") != true:
		issues.append("physical_view_not_built")
	if view.get("runtimeEnabled") != false:
		issues.append("unexpected_runtime_flag")
	if population.get("configured") != true:
		issues.append("population_not_configured")
	if population.get("rewardEnabled") != false:
		issues.append("unexpected_reward_flag")
	var sum := 0
	var valid := true
	for key in ["active", "dormant", "pending", "dead", "total", "lastBatch"]:
		var value = population.get(key)
		if not value is int or value < 0:
			issues.append("invalid_" + key)
			valid = false
		elif key in ["active", "dormant", "pending", "dead"]:
			sum += value
	if valid:
		if sum != population.total or population.get("balanced") != true:
			issues.append("population_not_balanced")
		if population.lastBatch > 32:
			issues.append("activation_batch_exceeded")
		if view.get("candidateMembers") != population.total:
			issues.append("candidate_count_mismatch")
	return {"ok": issues.is_empty(), "scope": "092A_pilot_only", "issues": issues, "observed_members": sum if valid else -1, "visual_verified": false, "campaign_verified": false}
