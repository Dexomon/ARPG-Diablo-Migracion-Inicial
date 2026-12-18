extends SceneTree
const B = preload("res://scripts/world_v2/season_objective_compatibility/crosswalk.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed season_objective_compatibility")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var source: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(B.SOURCE))
	var report := B.audit(source)
	if report.is_empty() or report.references.size()!=33 or report.seasonTiers!=10: return false
	var events := []
	for i in 5:
		events.append({"id":"act/"+str(i),"kind":"campaign","target":"f"+str(i),"count":1,"tier":0})
	for a in B.Endgame.Activities.list_types():
		events.append({"id":"proof/"+a.id,"kind":"activity","target":a.id,"count":1,"tier":5 if a.id=="extreme_rift" else 0})
	if not B.evidence(events) or B.evidence(events+events): return false
	events.back().tier=0
	if B.evidence(events): return false
	source.ids.append("camp1")
	if not B.audit(source).is_empty(): return false
	source.ids.pop_back()
	source.spt[0]+=1
	print("122B refs=",report.references.size()," browserOnly=",report.browserOnly.size())
	return B.audit(source).is_empty()
