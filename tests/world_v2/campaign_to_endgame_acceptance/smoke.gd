extends SceneTree
const B = preload("res://scripts/world_v2/campaign_to_endgame_acceptance/acceptance.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed campaign_to_endgame_acceptance")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	for group in ["orders","rifts","travel"]:
		var diff := B.Manifest.inspect(group)
		if diff.is_empty() or diff.missing.size()+diff.conflicts.size()>0: return false
	var levels := range(1,71)
	var acts := []
	for i in 5:
		acts.append({"id":"complete/"+str(i),"kind":"campaign","target":"f"+str(i),"tier":0,"count":1})
	var quotes := []
	var goals := []
	for name in ["contract","rift"]:
		var c := {"activityType":name,"cls":"guerrero","level":70,"difficultyIndex":3,"unlockedTorment":0,
			"highestRift":0,"tier":0,"stones":0,"seed":42,"runId":"test/"+name}
		quotes.append(B.Pool.Adapter.Plans.Activities.entry_quote(c))
		goals.append({"id":"result/"+name,"kind":"activity","target":name,"tier":0,"count":1})
	var board := B.Pool.Board.generate_offers(42,"check",70)
	var ids := B.Pool.Objectives.catalog(4).map(func(row):return row.id)
	if B.Pool.project(4,quotes[0],"check",board,ids,[]).size()!=5: return false
	var view := B.review(levels,acts,quotes,goals)
	if view.is_empty() or view.visualAcceptance or view.steps.size()!=12: return false
	var short := levels.duplicate()
	short[44]=44
	if not B.review(short,acts,quotes,goals).is_empty(): return false
	if not B.review(levels,acts.slice(1),quotes,goals).is_empty(): return false
	if not B.review(levels,acts,quotes,[goals[0],goals[0]]).is_empty(): return false
	quotes[1].timeLimitMs=99
	print("128B levels=70 acts=5 activities=2 checks=",view.steps.size())
	return B.review(levels,acts,quotes,goals).is_empty()
