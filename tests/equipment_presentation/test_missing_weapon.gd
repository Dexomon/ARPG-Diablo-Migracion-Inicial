extends SceneTree
const Catalog=preload("res://scripts/equipment_presentation/catalog.gd")
const Gallery=preload("res://scenes/qa/equipment_presentation_weapons.tscn")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var catalog:=Catalog.new()
	var row:=catalog.resolve("arco","arma")
	var checks:Array[bool]=[not ResourceLoader.exists(Catalog.ROOT+"weapons/arco.glb"),not row.available,row.reason=="missing_model",not row.has("scene")]
	var view:=Gallery.instantiate()
	root.add_child(view)
	await process_frame
	checks.append(view.select_base("arco"))
	var state:Dictionary=view.inspection()
	checks.append(not state.mesh and state.preview and state.text.contains("no disponible"))
	checks.append(view.select_base("daga") and view.inspection().mesh)
	view.queue_free()
	await process_frame
	print("WEAPON_MISSING ",checks.count(true),"/",checks.size())
	quit(0 if checks.all(func(x):return x) else 1)
