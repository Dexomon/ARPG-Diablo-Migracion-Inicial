extends SceneTree
const Review = preload("res://scripts/world_v2/parity_review/parity_review.gd")
func _initialize()->void:
	var r:=Review.review()
	if not Review.validate_manifest() or r.entries.size()!=10 or r.gaps.size()!=10 or r.activationAllowed:
		quit(1)
		return
	print(JSON.stringify(r))
	quit(0)
