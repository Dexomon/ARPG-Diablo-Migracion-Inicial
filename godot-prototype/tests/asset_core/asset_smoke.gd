extends SceneTree
const Catalog = preload("res://scripts/asset_core/asset_catalog.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		printerr("FAIL: ", label)

func inspect_asset(asset: Dictionary, manifest: Dictionary) -> void:
	var key: String = asset.modelKey
	var path: String = asset.resourcePath
	check(path == Catalog.PREFIX + key + ".gltf", "safe path " + key)
	check(asset.scale == 1.0 and is_equal_approx(asset.forwardYaw, PI / 2.0), "units and forward " + key)
	check((Basis(Vector3.UP, asset.forwardYaw) * Vector3.RIGHT).is_equal_approx(Vector3.FORWARD), "forward to -Z")
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	check(doc is Dictionary and doc.scenes.size() == 1 and doc.scenes[0].nodes.size() == 1, "standalone " + key)
	if not doc is Dictionary: return
	check(doc.buffers.size() == 1 and doc.buffers[0].uri.begins_with("data:application/octet-stream;base64,"), "internal buffer " + key)
	check(not doc.has("images") and not doc.has("textures") and not doc.has("cameras") and not doc.has("extensions"), "no external textures/cameras/lights " + key)
	check(FileAccess.get_file_as_bytes(path).size() == manifest[key].bytes, "bytes " + key)
	var packed := load(path) as PackedScene
	check(packed != null, "PackedScene " + key)
	if packed == null: return
	var scene := packed.instantiate()
	var triangles := 0
	var bounds := AABB()
	var first := true
	var meshes := scene.find_children("*", "MeshInstance3D", true, false)
	check(not meshes.is_empty(), "meshes " + key)
	for node in scene.find_children("*", "Node3D", true, false):
		check(node.transform.is_finite(), "finite transform " + key)
	for mesh in meshes:
		var trans := Transform3D.IDENTITY
		var current := mesh as Node3D
		while current != null:
			trans = current.transform * trans
			current = current.get_parent() as Node3D
		var bb: AABB = trans * mesh.get_aabb()
		bounds = bb if first else bounds.merge(bb)
		first = false
		for surface in range(mesh.mesh.get_surface_count()):
			var arrays: Array = mesh.mesh.surface_get_arrays(surface)
			triangles += int((arrays[Mesh.ARRAY_INDEX].size() if arrays[Mesh.ARRAY_INDEX] != null else arrays[Mesh.ARRAY_VERTEX].size()) / 3.0)
			var material := mesh.mesh.surface_get_material(surface) as StandardMaterial3D
			check(material != null and material.albedo_texture == null and Vector4(material.albedo_color.r, material.albedo_color.g, material.albedo_color.b, material.albedo_color.a).is_finite(), "original color material " + key)
	check(bounds.is_finite() and bounds.size.x > 0 and bounds.size.y > 0 and bounds.size.z > 0 and bounds.size.length() < 15.0, "dimensions " + key)
	check(triangles == int(manifest[key].triangles), "triangle count " + key)
	var clips := []
	for player in scene.find_children("*", "AnimationPlayer", true, false):
		clips.append_array(player.get_animation_list())
	check(clips.size() == 5, "five real clips " + key)
	for source_clip in manifest[key].clips:
		check(source_clip.replace("/", "_") in clips, "clip " + source_clip)
	for clip in asset.clips.values():
		check(clip in clips, "api clip " + clip)
	print(key, " | ", triangles, " triangles | ", bounds.size, " m | ", clips)
	scene.free()

func _initialize() -> void:
	var manifest: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Catalog.PREFIX + "manifest.json"))
	var rows := Catalog.list_creature_assets()
	check(rows.size() == 79 and rows.size() == Creatures.list_creatures().size(), "complete roster")
	var found := 0
	for row in rows:
		check(row == Catalog.creature_asset(row.creatureId), "query " + row.creatureId)
		if row.available:
			found += 1
			check(row.modelKey in Catalog.MODELS and row.creatureId.begins_with(Creatures.get_creature(row.creatureId).biome + "-"), "known model")
		else:
			check(row.resourcePath == "" and row.scale == 1.0 and row.clips.is_empty(), "fallback")
	check(found == 21, "mapped species")
	check(Catalog.creature_asset("unknown").is_empty() and Catalog.class_asset("bad").is_empty() and Catalog.model_asset("../bad").is_empty(), "unknown ids")
	check(not Catalog.creature_asset("ash-archerS").available and not Catalog.creature_asset("citadel-golem").available, "no inappropriate substitution")
	check(Catalog.creature_asset("forest-goblin").modelKey == "goblin-forest", "forest model")
	check(Catalog.creature_asset("ash-goblin").modelKey == "goblin-ash", "ash model")
	check(Catalog.creature_asset("citadel-skeleton").modelKey == "skeleton-citadel", "citadel model")
	var copy := Catalog.creature_asset("forest-goblin")
	copy.clips.idle = "corrupt"
	check(Catalog.creature_asset("forest-goblin").clips.idle != "corrupt", "independent copies")
	rows.clear()
	check(Catalog.list_creature_assets().size() == 79, "independent list")
	for key in Catalog.MODELS:
		inspect_asset(Catalog.model_asset(key), manifest)
	for cls in Catalog.CLASSES:
		inspect_asset(Catalog.class_asset(cls), manifest)
	print("ASSET_CORE: ", checks, " checks; ", failures, " failures; ", found, "/79 mapped")
	quit(1 if failures else 0)
