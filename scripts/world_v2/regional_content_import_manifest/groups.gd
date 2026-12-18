extends RefCounted
const Inventory = preload("res://scripts/world_v2/endgame_activity_dependencies/inventory.gd")
const FILE := "res://scripts/world_v2/regional_content_import_manifest/inventory.json"
const ACTIONS := {
	"scripts/activities/activity_rules.gd":"keep_region_support",
	"scripts/world_v2/integration_fixtures/world_fixture.gd":"keep_population_expansion",
	"scripts/world_v2/waypoint_route_acceptance/waypoint_acceptance.gd":"evaluate_171B",
	"scripts/world_v2/campaign_objective_routes/objective_routes.gd":"check_chain_preload"
}

static func inspect(group: String, root: String="res://") -> Dictionary:
	var diff := Inventory.compare(group,root,FILE)
	if diff.is_empty(): return {}
	var steps := []
	for path in diff.review:
		steps.append({"path":path,"action":ACTIONS.get(path,"review_before_use")})
	return {"reuse":diff.matched,"missing":diff.missing,"conflicts":steps,"runtimeEnabled":false}
