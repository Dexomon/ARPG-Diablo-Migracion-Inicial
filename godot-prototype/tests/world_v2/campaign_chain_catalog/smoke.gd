extends SceneTree
const B = preload("res://scripts/world_v2/campaign_chain_catalog/campaign.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed campaign_chain_catalog")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var tasks := B.catalog()
	var records := []
	if tasks.size()!=60: return false
	for id in tasks:
		var task: Dictionary=tasks[id]
		var state := B.resume(records)
		if state.is_empty() or state!=B.resume(records) or state.next!=task: return false
		records.append({"task":id,"target":task.target,"returnedTo":task.hub,"confirmed":true,"receipt":"fixture/"+id})
	var done := B.resume(records)
	if done.is_empty() or not done.next.is_empty(): return false
	for key in ["receipt","task","target","returnedTo","confirmed"]:
		var bad := records.duplicate(true)
		bad[14][key]=false if key=="confirmed" else records[0][key]
		if not B.resume(bad).is_empty(): return false
	print("137B prefixes=",records.size()+1)
	return B.resume(records.slice(1)).is_empty()
