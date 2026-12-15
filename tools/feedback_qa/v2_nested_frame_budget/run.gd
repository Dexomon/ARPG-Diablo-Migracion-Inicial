extends SceneTree
const Driver=preload("res://scripts/presentation_v2/v2_nested_frame_budget/driver.gd")
const Collector=preload("res://scripts/presentation_v2/frame_pacing_diagnostics/collector.gd")
var _limit:=30
func _initialize()->void:call_deferred("_run")
func _sample(scene,stage:String)->bool:
	await process_frame
	var before:=Driver.observe(scene)
	if before.is_empty():return false
	var c:=Collector.new()
	if not c.begin(true,"custom-preview",20,_limit):return false
	while c.active():
		await process_frame
		if not c.observe():return false
	var report:=Driver.tag(stage,before,Driver.observe(scene),c.report())
	if report.is_empty():return false
	print(JSON.stringify(report))
	return true
func _run()->void:
	var args:=OS.get_cmdline_user_args()
	if "--edran-nested-budget" not in args:print("NOT RUN: explicit opt-in required");quit(2);return
	_limit=120 if "--full" in args else 30
	var source=load("res://tools/world_v2/combat_preview.tscn")
	if not source is PackedScene:print("BLOCKED: A pilot missing");quit(2);return
	var scene=source.instantiate()
	root.add_child(scene)
	await process_frame
	var ok:bool=await _sample(scene,"region_f0")
	if ok:ok=Driver.travel_gate(scene,"hub/act-0")
	if ok:ok=await _sample(scene,"hub_after_actual_gate")
	# Fresh selector load explicitly distinguished from travel; low-level f0 cannot reach all ruins.
	if ok:ok=Driver.select_region(scene,"r0")
	if ok:ok=await _sample(scene,"ruins_fresh_selector")
	if ok:ok=Driver.enter_dungeon(scene)
	if ok:ok=await _sample(scene,"nested_dungeon")
	if ok:ok=Driver.return_nested(scene)
	if ok:ok=await _sample(scene,"returned_same_ruins")
	if ok:ok=Driver.select_region(scene,"hub/act-0")
	if ok:ok=await _sample(scene,"hub_fresh_selector")
	if ok:ok=scene._start_rift(false)
	if ok:ok=await _sample(scene,"normal_rift")
	if ok:ok=Driver.return_nested(scene)
	if ok:ok=await _sample(scene,"returned_same_hub")
	scene.free()
	await process_frame
	quit(0 if ok else 1)
