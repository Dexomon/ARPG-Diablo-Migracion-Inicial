extends SceneTree
const Visual = preload("res://scripts/visual.gd")
const Assets = preload("res://scripts/asset_core/asset_catalog.gd")
const Catalog = preload("res://scripts/encounter_core/creature_catalog.gd")
const Creatures = preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
const Outline = preload("res://scripts/presentation_v2/target_readability/outline_preview.gd")
var checks := 0
var failures := 0

func verify(value: bool, label: String) -> void:
	checks += 1
	if not value:
		failures += 1
		printerr("FAIL ", label)

func _initialize() -> void:
	call_deferred("_run")

func _mesh_list(node: Node, result: Array[MeshInstance3D]) -> void:
	if node is MeshInstance3D and node.mesh != null and node.is_visible_in_tree():
		result.append(node)
	for child in node.get_children():
		_mesh_list(child, result)

func _check(scope: Node3D, controller: Outline, path: String, front_x: bool, label: String, fallback_expected := false) -> void:
	var visual := Visual.new()
	scope.add_child(visual)
	visual.setup(path, Color.WHITE, 0.35, 1.6, front_x)
	verify((visual.model == null) == fallback_expected, "load " + label)
	var meshes: Array[MeshInstance3D] = []
	_mesh_list(visual, meshes)
	verify(not meshes.is_empty(), "meshes " + label)
	var old := {}
	for mesh in meshes:
		old[mesh] = mesh.material_overlay
	visual.set_selected(true)
	visual.set_selected(true)
	for mesh in meshes:
		verify(mesh.material_overlay is ShaderMaterial, "baseline select " + label)
	visual.set_selected(false)
	for mesh in meshes:
		verify(mesh.material_overlay == old[mesh], "baseline restore")
	verify(controller.set_target(visual), "candidate select")
	verify(controller.inspection().ownedMeshes == meshes.size(), "candidate count")
	verify(controller.set_target(visual), "candidate repeat")
	if not meshes.is_empty():
		var original := meshes[0].material_overlay
		verify(controller.set_style("cyan", 0.065), "style")
		verify(meshes[0].material_overlay == original, "no realloc")
	var player := Creatures.animation_player(visual)
	if not fallback_expected:
		var clip := Creatures.clip_name(player, "walk")
		verify(clip != &"", "walk " + label)
		if clip != &"":
			player.play(clip)
			player.advance(0.2)
			controller.refresh()
	controller.clear()
	for mesh in meshes:
		verify(mesh.material_overlay == old[mesh], "candidate restore")
	visual.free()

func _run() -> void:
	var scope := Node3D.new()
	root.add_child(scope)
	var controller := Outline.new()
	scope.add_child(controller)
	verify(controller.configure(scope), "scope")
	verify(not controller.set_style("bad", 0.05) and not controller.set_style("amber", NAN), "invalid style")
	verify(not controller.set_style("cyan", 0.0) and not controller.set_style("cyan", 0.2), "invalid width")
	verify(not controller.set_target(scope), "scope cannot select")
	var external := Node3D.new()
	root.add_child(external)
	verify(not controller.set_target(external), "reject external")
	external.free()
	_check(scope, controller, "", false, "fallback", true)
	for cls in Assets.CLASSES:
		var model := Assets.class_asset(cls)
		_check(scope, controller, model.resourcePath, true, cls)
	var creatures := Creatures.new()
	var seen := {}
	for row in Catalog.list_creatures():
		var record := creatures.resolve(row.id, 0)
		verify(not record.is_empty(), "registry " + row.id)
		if record.is_empty() or seen.has(record.modelKey):
			continue
		seen[record.modelKey] = true
		_check(scope, controller, record.resourcePath, record.sourceFrontX, row.id)
	# A visible child under hidden ancestor must not acquire an overlay.
	var parent := Node3D.new()
	scope.add_child(parent)
	var m := MeshInstance3D.new()
	m.mesh = BoxMesh.new()
	parent.add_child(m)
	var baseline := StandardMaterial3D.new()
	m.material_overlay = baseline
	verify(controller.set_target(parent), "mesh target")
	verify(m.material_overlay is ShaderMaterial, "initial")
	parent.hide()
	controller.refresh()
	verify(m.material_overlay == baseline and controller.inspection().ownedMeshes == 0, "ancestor hidden")
	parent.show()
	controller.refresh()
	verify(m.material_overlay is ShaderMaterial, "visible again")
	var external_overlay := StandardMaterial3D.new()
	m.material_overlay = external_overlay
	controller.refresh()
	controller.refresh()
	verify(m.material_overlay == external_overlay and controller.inspection().displacedMeshes == 1, "concurrent owner")
	controller.clear()
	verify(m.material_overlay == external_overlay, "preserve external")
	verify(controller.set_target(parent), "reselect")
	parent.free()
	verify(not controller.inspection().hasTarget and controller.inspection().ownedMeshes == 0, "target exit cleanup")
	# Synthetic fallback actors exercise selection transitions without claiming GPU performance.
	for size in [32, 64, 128]:
		var group := Node3D.new()
		scope.add_child(group)
		var actors: Array[Node3D] = []
		for i in range(size):
			var actor := Visual.new()
			group.add_child(actor)
			actor.setup("", Color.GRAY, 0.32, 1.3)
			actors.append(actor)
		var started := Time.get_ticks_usec()
		for actor in actors:
			verify(controller.set_target(actor), "horde switch")
			verify(controller.inspection().ownedMeshes == 1, "one selected")
		controller.clear()
		print("OUTLINE_TRANSITIONS ", size, " ", float(Time.get_ticks_usec() - started) / 1000.0, " ms CPU")
		for actor in actors:
			var mesh := actor.get("fallback") as MeshInstance3D
			verify(mesh != null and mesh.material_overlay == null, "horde restore")
		group.free()
	scope.free()
	print("TARGET_READABILITY ", checks - failures, "/", checks)
	quit(0 if failures == 0 else 1)
