extends SceneTree
const Content = preload("res://scripts/quest_content_v2/acts_ii_v/act_content.gd")
const Bosses = preload("res://scripts/encounter_ecology_v2/boss_design/act_boss_design.gd")
func _initialize() -> void:
	if not Content.validate_catalog():
		quit(1)
		return
	for act in range(1,5):
		if Content.campaign_projection(act).size()!=7:
			quit(1)
			return
		for prefix in ["f","c","h","r","m","s","l"]:
			var zone: String=prefix+str(act)
			if Content.list_for_zone(zone).size()!=1 or not Content.offers("tablon",zone,{}).is_empty():
				quit(1)
				return
		var row := Bosses.describe("l"+str(act))
		if row.is_empty():
			quit(1)
			return
		for phase in range(4):
			if Bosses.phase_intent(row.zoneId,row.bossId,phase).get("phase",-1)!=phase:
				quit(1)
				return
		if not Bosses.phase_intent(row.zoneId,"unknown",0).is_empty():
			quit(1)
			return
	print("053B catalog candidate smoke OK")
	quit(0)
