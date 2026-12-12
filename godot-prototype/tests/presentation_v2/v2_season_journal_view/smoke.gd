extends SceneTree
const V=preload("res://scripts/presentation_v2/v2_season_journal_view/journal.gd")
func _initialize()->void:
	var s={"version":"edran-endgame-1","periodId":"2026-12","progress":{"season-tier-1":5000},"claimed":{}}
	var r=V.project(s,true,["season-tier-1"])
	assert(r.size()==33)
	var season=r.filter(func(o):return o.id=="season-tier-1")[0]
	assert(season.value==50.0 and season.target==50.0)
	assert(V.project(s,false).is_empty())
	s.progress["season-tier-1"]=5001
	assert(V.project(s,true).is_empty())
	quit()
