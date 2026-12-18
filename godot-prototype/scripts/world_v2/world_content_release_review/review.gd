extends RefCounted
const Contracts = preload("res://scripts/world_v2/world_v2_contract_consolidation/contracts.gd")
const Groups = preload("res://scripts/world_v2/regional_content_import_manifest/groups.gd")
const RESULTS := "res://scripts/world_v2/world_content_release_review/evidence.json"

# Input root is B's complete source tree. Destination is a read-only A tree.
static func review(evidence: Dictionary, destination: String) -> Dictionary:
	if evidence.get("mode")!="headless" or not evidence.get("rows") is Array or evidence.rows.size()!=23: return {}
	var matrix: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(Contracts.FILE))
	var result := Contracts.audit(matrix)
	if result.is_empty() or not result.drift.is_empty(): return {}
	var tests := []
	for i in 23:
		var row: Dictionary=evidence.rows[i]
		var n := i+107
		if row.block!=n or row.summary.is_empty() or row.files.size()!=3: return {}
		if n<129 and row.commit!=matrix.entries["GODOT-%dB"%n].commit: return {}
		for summary in row.summary:
			if not summary.begins_with("%dB "%n): return {}
		for path in row.files:
			if path.contains("..") or path.is_absolute_path(): return {}
			var file := "res://"+str(path)
			if not FileAccess.file_exists(file) or FileAccess.get_sha256(file)!=row.files[path]: return {}
			if path.ends_with("/smoke.gd"): tests.append(path)
	if tests.size()!=23: return {}
	var groups := {}
	for name in ["travel","events","orders","secrets","rifts","qa"]:
		groups[name]=Groups.inspect(name,destination)
		if groups[name].is_empty(): return {}
	return {"reviewed":tests,"groups":groups,"requiresGate":true,"runtimeEnabled":false}
