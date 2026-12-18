extends SceneTree
const B = preload("res://scripts/world_v2/quest_interaction_fixtures/contact.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed quest_interaction_fixtures")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var session := B.Session.new()
	if not session.configure("fixture"): return false
	var original := session.export_checkpoint()
	var journal := session.snapshot()
	var records := []
	var actions := {}
	var checked := 0
	for task in B.Chapters.catalog().values():
		if task.act!=0: break
		var p := Vector2i(4,4)
		if task.kind=="inspect":
			var m := B.Chapters.CHAPTERS[0].Routes.Travel.Fixture.layout(task.zone,42,1,0)
			var matches: Array=m.sites.filter(func(s):return s.siteId==task.target)
			if matches.size()!=1: return false
			p=B.Paths._cell(m,matches.front())
		var anchors := {task.target:p}
		var first := B.inspect(records,journal,task.zone,p,anchors,[])
		if first.is_empty() or first!=B.inspect(records,session.snapshot(),task.zone,p,anchors,[]): return false
		if not B.inspect(records,journal,task.zone,p+Vector2i(2,0),anchors,[]).is_empty(): return false
		if not B.inspect(records,journal,task.zone,p,anchors,[task.target]).is_empty(): return false
		actions[first.action]=true
		records.append({"task":task.id,"receipt":"probe/"+task.id,"target":task.target,"returnedTo":task.hub,"confirmed":true})
		checked+=1
	print("138B contacts=",checked," actions=",actions.size())
	return checked==12 and actions.size()==3 and original==session.export_checkpoint()
