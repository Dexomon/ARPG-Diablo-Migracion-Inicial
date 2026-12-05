extends SceneTree

const Atlas := preload("../../scripts/passives/passive_atlas.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var f := FileAccess.open(args[0],FileAccess.READ) if args.size()==1 else null
	if not f:
		quit(2)
		return
	var atlas := Atlas.pilot()
	var found := []
	var probes := 0
	while f.get_position()<f.get_length() and probes<8:
		probes+=1
		var row: Dictionary=JSON.parse_string(f.get_line())
		var result: Dictionary=atlas.callv(row.op,row.args)
		var accepted := not result.is_empty()
		if row.js!=accepted: found.append(row.label)
		print(row.label," JS=",row.js," Godot=",accepted)
	print("divergencias=",found)
	# Baseline for frozen #56. Rerun after A approves a compatibility change.
	quit(0 if probes==8 and f.get_position()==f.get_length() and found==["null-jewels","null-revision","non-string-removal","trailing-comma"] else 1)
