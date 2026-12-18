extends SceneTree
const B = preload("res://scripts/world_v2/adventure_contract_pool/pool.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed adventure_contract_pool")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var seen := {}
	var ctx := {"activityType":"contract","cls":"guerrero","level":70,"difficultyIndex":3,
		"unlockedTorment":0,"highestRift":0,"tier":0,"stones":0,"seed":42,"runId":"check"}
	var q := B.Adapter.Plans.Activities.entry_quote(ctx)
	for act in 5:
		var board := "adventure/"+str(act)
		var offers := B.Board.generate_offers(42,board,70)
		var ids := B.Objectives.catalog(act).map(func(row): return row.id)
		var pool := B.project(act,q,board,offers,ids,[])
		if pool.size()!=5 or B.project(act,q,board,offers,ids,[pool[0].offerId]).size()!=4: return false
		for item in pool:
			if seen.has(item.offerId) or item.objectiveRef not in ids: return false
			seen[item.offerId]=true
		offers[1].goal+=1
		if not B.project(act,q,board,offers,ids,[]).is_empty(): return false
	print("117B contracts=",seen.size())
	return seen.size()==25
