extends SceneTree
const M=preload("res://scripts/presentation_v2/v2_integration_asset_manifest/manifest.gd")
func _initialize()->void:
	var m=M.read()
	var r=M.validate(m)
	assert(r.get("verifiedManifest")==true and r.files==128 and r.missingFiles.is_empty())
	assert(not r.engineTestsCertified and r.activation=="none")
	quit()
