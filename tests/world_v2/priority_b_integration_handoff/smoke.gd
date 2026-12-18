extends SceneTree
const Handoff = preload("res://scripts/world_v2/priority_b_integration_handoff/handoff.gd")
func _initialize() -> void:
	var data := Handoff.read_manifest()
	if data.is_empty() or data.items.size()!=7 or data.items[0].id!="171B":
		printerr("Manifest order")
		quit(1)
		return
	var local := "--b-only" in OS.get_cmdline_user_args()
	var report := Handoff.inspect(data,not local)
	if report.is_empty() or not report.conflicts.is_empty():
		printerr(report.get("conflicts",[]))
		printerr("Dependency mismatch")
		quit(1)
		return
	for item in data.items:
		if not item.files.has(item.smoke) or item.head.length()!=40:
			printerr("Missing smoke or SHA")
			quit(1)
			return
		for path in item.files:
			var expected: Dictionary=item.files[path]
			if report.actions[path]!="present" or Handoff.classify(expected,"modified")!="conflict":
				printerr(path)
				printerr("Unexpected file digest")
				quit(1)
				return
			var previous := "add" if expected.prior.is_empty() else "replace"
			if expected.prior==expected.sha256: previous="present"
			if Handoff.classify(expected,expected.prior)!=previous:
				printerr("Prior classification ",path)
				quit(1)
				return
	print("178B modules=",data.items.size()," delivered=",report.actions.size()," closure=",report.checked)
	quit(0 if local or report.checked==data.files.size() else 1)
