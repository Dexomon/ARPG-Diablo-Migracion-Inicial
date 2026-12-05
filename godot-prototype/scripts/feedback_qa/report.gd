extends RefCounted
const Metrics=preload("res://scripts/feedback_qa/metrics.gd")
const SCHEMA:="edran-feedback-qa-1"
static func metadata()->Dictionary:
	var h:=DisplayServer.get_name()=="headless"
	var gpu:Variant=null if h else RenderingServer.get_video_adapter_name()
	return {"schema":SCHEMA,"headless":h,"measurement":"CPU headless; physical GPU not measured" if h else "rendered frame intervals, not GPU timing","godot":Engine.get_version_info().string,"os":OS.get_name(),"osVersion":OS.get_version(),"processor":OS.get_processor_name(),"logicalProcessors":OS.get_processor_count(),"renderer":RenderingServer.get_current_rendering_method(),"screenSize":[DisplayServer.window_get_size().x,DisplayServer.window_get_size().y],"gpu":gpu,"configuredMaxFps":Engine.max_fps,"vsync":DisplayServer.window_get_vsync_mode() if not h else null}
static func export_reports(prefix:String,metadata_record:Dictionary,scenarios:Array)->bool:
	# Intentional confinement; only QA output in user://feedback_qa.
	if prefix.is_empty() or not prefix.is_valid_filename() or prefix.contains(".") or prefix.length()>64 or scenarios.is_empty(): return false
	if metadata_record.get("schema")!=SCHEMA: return false
	for scenario in scenarios:
		if not scenario is Dictionary or not scenario.get("actorCount") is int or not scenario.get("samples") is Array or scenario.samples.is_empty(): return false
		var validator:=Metrics.new()
		for row in scenario.samples:
			if not row is Dictionary or not validator.record(row): return false
	var directory:="user://feedback_qa"
	if DirAccess.make_dir_recursive_absolute(directory)!=OK: return false
	var json:=FileAccess.open(directory+"/"+prefix+".json",FileAccess.WRITE)
	if json==null: return false
	json.store_string(JSON.stringify({"metadata":metadata_record,"scenarios":scenarios},"\t"))
	json.close()
	var csv:=FileAccess.open(directory+"/"+prefix+".csv",FileAccess.WRITE)
	if csv==null: return false
	var keys:=Metrics.REQUIRED+Metrics.OPTIONAL
	var title:=PackedStringArray(["actorCount","sample"])
	title.append_array(PackedStringArray(keys))
	csv.store_csv_line(title)
	for scenario in scenarios:
		for i in range(scenario.samples.size()):
			var row:Dictionary=scenario.samples[i]
			var line:=PackedStringArray([str(scenario.actorCount),str(i)])
			for key in keys:
				line.append("" if row.get(key)==null else str(row[key]))
			csv.store_csv_line(line)
	csv.close()
	return true
