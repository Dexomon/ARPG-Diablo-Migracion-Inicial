extends SceneTree
const Review = preload("res://scripts/world_v2/integration_ready_review/review.gd")
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var acts := [1,2,3,4,5] if args.is_empty() else [int(args[0])]
	for act in acts:
		var report := Review.review("res://",act)
		if report.is_empty() or report.automaticImportAllowed or not report.missing.is_empty():
			quit(1)
			return
		var sample := Review.sample(act)
		if sample.is_empty() or sample.members<=0:
			printerr("sample failed ",act)
			quit(1)
			return
		print("105B ",JSON.stringify(sample)," matched=",report.matched," differences=",report.review.size())
		for item in report.review:
			print("manual review ",item.path," ",item.observed)
	if not Review.review("res://missing-tree",1).missing.size()>0:
		quit(1)
		return
	quit(0)
