extends RefCounted
const FILE := "res://scripts/world_v2/endgame_activity_dependencies/inventory.json"

static func compare(group: String, root: String="res://", manifest: String=FILE) -> Dictionary:
	var index: Variant=JSON.parse_string(FileAccess.get_file_as_string(manifest))
	if not index is Dictionary or not index.groups.has(group): return {}
	var spec: Dictionary=index.groups[group]
	var result := {"matched":[],"review":[],"missing":[],"base":index.base,"runtimeEnabled":false}
	for path in spec.entries:
		if path not in spec.paths: return {}
	for path in spec.paths:
		var row: Dictionary=index.files[path]
		for dep in row.deps:
			if dep not in spec.paths: return {}
		var file := root.path_join(path)
		if not FileAccess.file_exists(file): result.missing.append(path)
		elif FileAccess.get_sha256(file)!=row.sha256: result.review.append(path)
		else: result.matched.append(path)
	return result
