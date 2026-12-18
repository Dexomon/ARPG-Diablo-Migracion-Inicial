extends SceneTree
const B = preload("res://scripts/world_v2/act3_objective_chain/chapter.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed act3_objective_chain")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var tasks := B.chapter()
	if tasks.size()!=12: return false
	var hub: String=tasks[0].hub
	var access := [hub]
	var zones := {}
	var alternatives := 0
	for row in tasks:
		if row.zone!=hub and row.zone not in access: access.append(row.zone)
	for row in tasks:
		if row.zone!=hub: zones[row.zone]=true
		var result := B.Routes.plan(row,42,row.minLevel,access,[row.target])
		if result.is_empty() or result.back.back()!=hub or result.out.back()!=row.zone: return false
		if not B.Routes.plan(row,42,row.minLevel-1,access,[row.target]).is_empty(): return false
		if not B.Routes.plan(row,42,row.minLevel,access,[]).is_empty(): return false
		for j in range(1,result.out.size()):
			if B.Routes.Travel.World.gate(result.out[j-1],result.out[j]).is_empty(): return false
		if row.step>0 and row.requires!=tasks[row.step-1].id: return false
		if row.detour!="":
			var alt := B.Routes.plan(row,42,row.minLevel,access,[row.target,row.detour],true)
			if alt.get("contacts")!=[row.detour,row.target]: return false
			if not B.Routes.plan(row,42,row.minLevel,access,[row.target],true).is_empty(): return false
			alternatives+=1
	print("134B tasks=",tasks.size()," regions=",zones.size()," alternatives=",alternatives)
	return zones.size()==7 and alternatives==3 and tasks[10].kind=="guardian" and tasks[11].kind=="report"
