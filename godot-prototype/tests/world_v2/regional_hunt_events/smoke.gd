extends SceneTree
const B = preload("res://scripts/world_v2/regional_hunt_events/hunt.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed regional_hunt_events")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var trails := {}
	var active := 0
	for act in 5:
		var zone := "f"+str(act)
		var m := B.Rescue.Objectives.Routes.Fixture.layout(zone,42,act*14+1,3)
		var allowed := []
		var regular := []
		for pack in m.packs:
			for member in pack.members:
				allowed.append(member.id)
				if member.archetype=="normal": regular.append(member.id)
		var sites := ["site/"+zone+"/tower"]
		var task := B.project(m,sites,"visit",allowed)
		if task.is_empty() or B.project(m,sites,"visit",regular).get("available",true): return false
		if task.available:
			if act==0 or task.members.size()!=4 or not B.result(task,{}, {},task.members).is_empty(): return false
			if task.members[0] in regular: return false
			active+=1
		elif task.reason!="no_eligible_group" or task.has("members"): return false
		trails[task.trail]=true
	print("145B hunts=",trails.size()," eligible=",active)
	return trails.size()==5 and active==4
