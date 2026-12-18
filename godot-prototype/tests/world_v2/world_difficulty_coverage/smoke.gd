extends SceneTree
const B = preload("res://scripts/world_v2/world_difficulty_coverage/coverage.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed world_difficulty_coverage")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var m := B.Fixture.layout("f4",42,70,3)
	var accepted := 0
	var refused := 0
	for index in 24:
		var direct := B.Fixture.layout("f4",42,70,index)
		if direct.is_empty()!=(index>3): return false
		if direct.is_empty(): refused+=1
		else: accepted+=1
		var ctx := {"activityType":"rift","cls":"guerrero","level":70,"difficultyIndex":index,
			"unlockedTorment":maxi(0,index-3),"highestRift":0,"tier":0,"stones":0,"seed":42,"runId":"level"}
		var q := B.Activities.entry_quote(ctx)
		var p := B.describe(m,q)
		if p.is_empty() or p.request.combatDifficultyIndex!=index or p.request.geometryDifficultyIndex!=3: return false
		if index>3:
			ctx.unlockedTorment-=1
			if not B.describe(m,B.Activities.entry_quote(ctx)).is_empty(): return false
			ctx.level=69
			if not B.Activities.entry_quote(ctx).is_empty(): return false
	print("124B geometry=",accepted," refused=",refused," combat contexts=24")
	return accepted==4 and refused==20
