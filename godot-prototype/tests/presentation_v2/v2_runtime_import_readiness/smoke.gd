extends SceneTree
const M=preload("res://scripts/presentation_v2/v2_runtime_import_readiness/manifest.gd")
func _initialize()->void:
	var data:=M.read()
	var report:=M.inspect(data)
	assert(report.get("manifestValid")==true and report.files==65 and report.missingOwn.is_empty())
	assert(not report.engineCertified and not report.activate)
	quit()
