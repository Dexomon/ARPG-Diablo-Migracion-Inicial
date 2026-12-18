extends SceneTree
const Report = preload("res://scripts/world_v2/content_playtest_report/report.gd")
func _initialize() -> void:
	var cases := 0
	var guardians := 0
	for z in Report.Regression.World.list_regions():
		var sample := Report.case_for(z.id,42,0,[])
		if sample.is_empty() or not sample.secret.is_empty() or not sample.event.is_empty() or sample.observation.active!=null:
			quit(1)
			return
		if not sample.guardian.is_empty(): guardians+=1
		cases+=1
		print("CASE ",JSON.stringify(sample))
	print("106B cases=",cases," guardians=",guardians)
	quit(0 if cases==35 and guardians==5 else 1)
