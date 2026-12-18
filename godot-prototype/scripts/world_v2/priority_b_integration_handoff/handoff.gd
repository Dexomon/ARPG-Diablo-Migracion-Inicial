extends RefCounted
const MANIFEST := "res://scripts/world_v2/priority_b_integration_handoff/manifest.json"

static func read_manifest() -> Dictionary:
	var parsed: Variant=JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	return parsed if parsed is Dictionary else {}

static func _digest(path: String) -> String:
	var resource := "res://"+path
	return FileAccess.get_sha256(resource) if FileAccess.file_exists(resource) else ""

# Compare before copying. A previous 095B file is replaceable only at its
# pinned digest. Never label a divergent or deleted original as a new file.
static func classify(expected: Dictionary, actual: String) -> String:
	if actual==expected.sha256: return "present"
	if actual==expected.prior: return "add" if actual.is_empty() else "replace"
	return "conflict"

static func inspect(manifest: Dictionary, include_dependencies: bool=true) -> Dictionary:
	var actions := {}
	var conflicts := []
	var checked := {}
	for item in manifest.items:
		var queue: Array=item.consumers.duplicate()
		for file in item.files:
			var action := classify(item.files[file],_digest(file))
			actions[file]=action
			if action=="conflict": conflicts.append(file)
			queue.append(file)
		if not include_dependencies: continue
		while not queue.is_empty():
			var file: String=queue.pop_back()
			if checked.has(file): continue
			if not manifest.files.has(file): return {}
			checked[file]=true
			var entry: Dictionary=manifest.files[file]
			if not actions.has(file) and _digest(file)!=entry.sha256:
				conflicts.append(file)
			queue.append_array(entry.requires)
	return {"actions":actions,"conflicts":conflicts,"checked":checked.size(),"runtimeEnabled":false}
