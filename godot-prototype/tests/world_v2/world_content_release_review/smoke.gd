extends SceneTree
const B = preload("res://scripts/world_v2/world_content_release_review/review.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed world_content_release_review")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var evidence: Dictionary=JSON.parse_string(FileAccess.get_file_as_string(B.RESULTS))
	var result := B.review(evidence,"res://")
	if result.is_empty() or result.runtimeEnabled or not result.requiresGate: return false
	for group in result.groups.values():
		if not group.missing.is_empty() or not group.conflicts.is_empty(): return false
	evidence.rows[4].summary=[]
	if not B.review(evidence,"res://").is_empty(): return false
	print("130B smoke records=",result.reviewed.size()," groups=",result.groups.size())
	return result.reviewed.size()==23 and result.groups.size()==6
