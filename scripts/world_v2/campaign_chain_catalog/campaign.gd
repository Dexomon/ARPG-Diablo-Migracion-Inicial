extends RefCounted
const CHAPTERS := [
	preload("res://scripts/world_v2/act1_objective_chain/chapter.gd"),
	preload("res://scripts/world_v2/act2_objective_chain/chapter.gd"),
	preload("res://scripts/world_v2/act3_objective_chain/chapter.gd"),
	preload("res://scripts/world_v2/act4_objective_chain/chapter.gd"),
	preload("res://scripts/world_v2/act5_objective_chain/chapter.gd")
]
const Rules = preload("res://scripts/activities/activity_rules.gd")

static func catalog() -> Dictionary:
	var tasks := {}
	var previous := ""
	for i in CHAPTERS.size():
		var chapter: Array=CHAPTERS[i].chapter()
		if chapter.size()!=12: return {}
		for row in chapter:
			if row.act!=i or row.requires!=previous or tasks.has(row.id): return {}
			if row.requires!="" and not tasks.has(row.requires): return {}
			tasks[row.id]=row
			previous=row.id
	return tasks

# Evidence has already been authenticated by A. Only consume an exact prefix.
static func resume(confirmed: Array) -> Dictionary:
	if confirmed.size()>60: return {}
	var tasks := catalog()
	if tasks.size()!=60: return {}
	var ids := tasks.keys()
	var used := {}
	for i in confirmed.size():
		var e: Variant=confirmed[i]
		var task: Dictionary=tasks[ids[i]]
		if not Rules.shape(e,["task","receipt","target","returnedTo","confirmed"]): return {}
		if not Rules.ascii_id(e.receipt,128) or used.has(e.receipt) or e.confirmed!=true: return {}
		if e.task!=task.id or e.target!=task.target or e.returnedTo!=task.hub: return {}
		used[e.receipt]=true
	var next: Dictionary= {} if confirmed.size()==ids.size() else tasks[ids[confirmed.size()]]
	return {"completed":confirmed.size(),"next":next,"runtimeEnabled":false}
