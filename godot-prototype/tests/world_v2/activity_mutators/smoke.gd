extends SceneTree
const Mutators = preload("res://scripts/world_v2/activity_mutators/mutators.gd")
const Expeditions = preload("res://scripts/world_v2/expedition_content/expedition_data.gd")
var checks := 0
var failures := 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void:
	check(Mutators.validate_catalog(),"catalog")
	for plan in Expeditions.DATA:
		var zones: Array = []
		for zone in plan.route:
			if zone not in zones:
				zones.append(zone)
		for seed in range(30):
			for difficulty in range(24):
				var c := {"act":plan.act,"seed":seed,"level":70,"difficultyIndex":difficulty,
					"allowedTypes":[plan.activityType],"accessibleZones":zones,"planId":plan.id,
					"supportedMetrics":Mutators.METRICS.duplicate()}
				var view := Mutators.preview(c)
				if plan.activityType == "extreme_rift" and difficulty < 3:
					check(view.is_empty(),"extreme gate")
					continue
				check(not view.is_empty() and not view.get("selected",{}).is_empty(),"eligible")
				if view.is_empty() or view.get("selected",{}).is_empty():
					continue
				var row: Dictionary = view.selected
				check(view == Mutators.preview(c),"repeat")
				check(row.minDifficulty <= difficulty and row.activityType == plan.activityType,"compat")
				check(Mutators.simulate(c,{"metric":row.metric,"value":row.target,"canonicalCompleted":true}).get("assessment","") == "met","threshold")
				check(Mutators.simulate(c,{"metric":row.metric,"value":row.target,"canonicalCompleted":false}).get("assessment","") == "pending","pending")
				check(Mutators.simulate(c,{"metric":row.metric,"value":"invalid","canonicalCompleted":true}).is_empty(),"bad type")
				var bad: Dictionary = c.duplicate(true)
				bad.accessibleZones = []
				check(Mutators.preview(bad).is_empty(),"no access")
				bad = c.duplicate(true)
				bad.supportedMetrics = []
				check(Mutators.preview(bad).get("selected",{"unexpected":true}).is_empty(),"no support")
				view.selected.title = "mutation"
				check(Mutators.preview(c).selected.title != "mutation","copy")
	print("062B checks=",checks," failures=",failures)
	quit(0 if failures == 0 else 1)
