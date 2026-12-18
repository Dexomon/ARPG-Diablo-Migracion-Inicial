extends SceneTree
const Bundle = preload("res://scripts/world_v2/minimal_import_bundle/bundle.gd")
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var acts := [1,2,3,4,5] if args.is_empty() else [int(args[0])]
	for act in acts:
		var result := Bundle.fixture(act)
		if result.is_empty():
			printerr("failed act ",act)
			quit(1)
			return
		print("104B ",result)
	quit(0 if Bundle.compare(0).is_empty() and Bundle.compare(6).is_empty() else 1)
