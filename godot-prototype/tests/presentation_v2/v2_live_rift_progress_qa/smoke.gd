extends SceneTree
const Q=preload("res://scripts/presentation_v2/v2_live_rift_progress_qa/qa.gd")
const Run=preload("res://scripts/activities/rift_run.gd")
const Catalog=preload("res://scripts/activities/activity_catalog.gd")
func _initialize()->void:
	for extreme in [false,true]:
		var c={"activityType":"extreme_rift" if extreme else "rift","cls":"guerrero","level":70 if extreme else 1,"difficultyIndex":3 if extreme else 0,"unlockedTorment":0,"highestRift":0,"tier":1 if extreme else 0,"stones":1 if extreme else 0,"seed":42,"runId":"qa"}
		var run:=Run.new()
		var quote:=Catalog.entry_quote(c)
		assert(not quote.is_empty() and run.configure(c,quote.receiptId,0))
		var s:=run.snapshot();s.merge({"remaining":0,"exitUnlocked":false,"rewardEnabled":false})
		var result:=Q.inspect(s,true,1,0 if extreme else 1)
		assert(result.matchesMode and result.stoneMatchesEntry and result.timerHidden==not extreme)
		if extreme:assert(result.display.timerMs==900000 and run.advance(900000))
		else:assert(run.abandon(50,"abandon"))
		s=run.snapshot();s.merge({"remaining":0,"exitUnlocked":false,"rewardEnabled":false})
		assert(Q.inspect(s,true).terminal)
		assert(Q.inspect(s,false).is_empty())
	quit()
