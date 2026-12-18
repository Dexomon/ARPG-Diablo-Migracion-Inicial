extends SceneTree
const B = preload("res://scripts/world_v2/endgame_activity_dependencies/inventory.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed endgame_activity_dependencies")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	for name in ["contract","rift","extreme_rift"]:
		var result := B.compare(name)
		if result.is_empty() or not result.missing.is_empty() or not result.review.is_empty(): return false
		var missing := B.compare(name,"res://absent")
		if missing.missing.size()!=result.matched.size(): return false
		print("121B ",name," matched=",result.matched.size())
	return B.compare("other").is_empty()
