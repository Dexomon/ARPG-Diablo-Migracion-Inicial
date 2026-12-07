extends SceneTree
## Escribe únicamente fixtures de QA al directorio explícito. No use en runtime.
const E:=preload("res://scripts/map_expansion_content/expanded_map.gd")
func _initialize()->void:
	var args:=OS.get_cmdline_user_args()
	if args.size()!=1 or not DirAccess.dir_exists_absolute(args[0]):
		printerr("Uso: godot --headless --path godot-prototype --script tests/map_expansion_content/export_fixtures.gd -- /directorio/existente")
		quit(1)
		return
	for zone in E.ZONES:
		var m:=E.generate(zone,42,1,0)
		var measurements:=E.metrics(m)
		if measurements.is_empty(): quit(1);return
		var path:String=args[0].path_join("expanded-%s-42.json"%zone)
		var file:=FileAccess.open(path,FileAccess.WRITE)
		if file==null: quit(1);return
		file.store_string(JSON.stringify({"layout":m,"metrics":measurements})+"\n")
		file.close()
		print("FIXTURE ",path," ",measurements)
	quit()
