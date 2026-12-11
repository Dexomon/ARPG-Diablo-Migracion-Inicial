extends SceneTree
const Check = preload("res://scripts/quest_content_v2/continuity_checks/continuity.gd")
func _initialize()->void:
	var r := Check.report()
	print(JSON.stringify(r))
	if not r.errors.is_empty() or r.campaign.size()!=41 or r.quests.size()!=35 or r.services.size()!=16 or r.regions.size()!=35 or r.runtimeCertified or r!=Check.report():
		quit(1)
		return
	quit(0)
