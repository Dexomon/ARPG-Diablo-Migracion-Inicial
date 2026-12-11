extends SceneTree
const M = preload("res://scripts/world_v2/integration_manifest/manifest.gd")
func _initialize() -> void:
	var r:=M.review()
	var s:=M.snapshot()
	var ok:bool=r.unresolved.is_empty() and not r.automaticImportAllowed and r.reuse.size()+r.candidateAdd.size()+r.requiresReview.size()==s.entries.size() and M.integration_gaps().size()==9
	print("066B static manifest smoke ",ok)
	quit(0 if ok else 1)
