extends RefCounted
const FILE := "res://scripts/world_v2/minimal_import_bundle/acts.json"

static func snapshot() -> Dictionary:
	var data: Variant=JSON.parse_string(FileAccess.get_file_as_string(FILE))
	return data if data is Dictionary and data.get("schema")=="edran-act-import-1" else {}

## Compare against a checkout or mounted project. No automatic replacement.
static func compare(act: int, root: String="res://") -> Dictionary:
	var data := snapshot()
	if act<1 or act>5 or data.is_empty(): return {}
	var spec: Dictionary=data.acts[act-1]
	var result := {"act":act,"entry":spec.entry,"reuse":[],"missing":[],"conflicts":[]}
	for path in spec.paths:
		var dep: Dictionary=data.files[path]
		for child in dep.deps:
			if child not in spec.paths: return {}
		var source := root.path_join(path)
		if not FileAccess.file_exists(source):
			result.missing.append(path)
		elif FileAccess.get_sha256(source)==dep.sha256:
			result.reuse.append(path)
		else:
			result.conflicts.append(path)
	return result

static func fixture(act: int) -> Dictionary:
	var review := compare(act)
	if review.is_empty() or not review.missing.is_empty() or not review.conflicts.is_empty(): return {}
	var spec: Dictionary=snapshot().acts[act-1]
	var adapter := load("res://"+spec.entry)
	var row: Dictionary=adapter.call(spec.method,spec.zone,42,int(spec.level),0)
	if not row.get("ok",false) or row.get("runtimeEnabled",true): return {}
	return {"act":act,"zone":spec.zone,"files":review.reuse.size(),"runtimeEnabled":false}
