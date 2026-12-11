extends SceneTree
const M = preload("res://scripts/presentation_v2/playtest_fixture_consolidation/manifest.gd")
func _initialize() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string("res://assets/edran_playtest_fixture_consolidation_v2/manifest.json"))
	if not data is Dictionary or not M.validate(data):
		quit(1)
		return
	quit(0)
