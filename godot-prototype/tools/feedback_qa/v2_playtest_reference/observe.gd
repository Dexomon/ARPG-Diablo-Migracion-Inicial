extends SceneTree
## Run against a disposable checkout containing A's exact 092A source and this module.
const Ref=preload("res://scripts/presentation_v2/v2_playtest_reference/reference.gd")
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var scene = load("res://tools/world_v2/combat_preview.tscn")
	if not scene is PackedScene:
		push_error("A pilot unavailable")
		quit(2)
		return
	var pilot = scene.instantiate()
	root.add_child(pilot)
	await process_frame
	var view = pilot.get("_view")
	var pop = pilot.get("_population")
	if not is_instance_valid(view) or not is_instance_valid(pop):
		pilot.free()
		quit(2)
		return
	var result := Ref.report(view.inspection(),pop.inspection())
	print(JSON.stringify(result))
	pilot.free()
	quit(0 if result.ok else 1)
