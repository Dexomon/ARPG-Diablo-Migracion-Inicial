extends RefCounted
const FILE := "res://scripts/world_v2/world_v2_contract_consolidation/matrix.json"

static func audit(matrix: Dictionary, root: String="res://") -> Dictionary:
	if matrix.get("schema")!="edran-world-contracts-1" or not matrix.get("entries") is Dictionary: return {}
	var index := {}
	var drift := []
	for number in range(99,129)+range(171,181):
		var tag := "GODOT-%03dB"%number
		var row: Dictionary=matrix.entries.get(tag,{})
		if row.is_empty() or row.authority!="A" or row.provider!="B" or row.commit.length()!=40 or not row.commit.is_valid_hex_number(): return {}
		if row.consumer.is_empty() or row.methods.is_empty() or row.failure.is_empty(): return {}
		if row.contract!="contracts/"+tag+".md" or not row.module.begins_with("scripts/world_v2/"): return {}
		if not row.sha256.has(row.contract) or not row.sha256.has(row.module) or index.has(row.module): return {}
		for path in row.sha256:
			if path.contains("..") or path.is_absolute_path(): return {}
			var file := root.path_join(path)
			if not FileAccess.file_exists(file) or FileAccess.get_sha256(file)!=row.sha256[path]:
				drift.append(path)
		index[row.module]=tag
	if index.size()!=matrix.entries.size(): return {}
	return {"contracts":index,"drift":drift,"runtimeEnabled":false}
