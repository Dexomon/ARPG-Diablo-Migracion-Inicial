extends SceneTree
const B = preload("res://scripts/world_v2/regional_content_import_manifest/groups.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed regional_content_import_manifest")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var index: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(B.FILE))
	var unique := {}
	for group in index.groups:
		var diff := B.inspect(group)
		if diff.is_empty() or not diff.conflicts.is_empty() or not diff.missing.is_empty(): return false
		for path in diff.reuse: unique[path]=true
	var counts := {"match":0,"absent":0,"review":0}
	for path in unique:
		var row: Dictionary=index.files[path]
		counts[row.status]+=1
		if row.status=="review" and not B.ACTIONS.has(path): return false
	print("127B groups=",index.groups.size()," files=",counts)
	return unique.size()==index.files.size() and counts=={"match":67,"absent":36,"review":4} and B.inspect("unknown").is_empty()
