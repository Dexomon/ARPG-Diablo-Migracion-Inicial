extends SceneTree
const A = preload("res://scripts/world_v2/act_integration_acceptance/acceptance.gd")
func _initialize()->void:
	var c:=A.checklist()
	if c.regions.size()!=28 or c.activationAllowed or not A.inspect("f0",0,0).is_empty():
		quit(1)
		return
	for row in c.regions:
		for seed in [0,17,42]:
			var result:=A.inspect(row.zoneId,seed,1)
			if not result.get("valid",false) or result.runtimeCertified or result.blockers.is_empty():
				push_error(str(result))
				quit(1)
				return
			print(JSON.stringify(result))
	quit(0)
