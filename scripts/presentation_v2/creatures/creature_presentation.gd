extends RefCounted
## GODOT-021D presentation only. A remains sole combat/spawn authority.
const Catalog = preload("res://scripts/encounter_core/creature_catalog.gd")
const REGISTRY := "res://assets/edran_creatures_v2/registry.json"
const CLIPS := ["idle", "walk", "attack", "defeat"]
var _data: Dictionary = {}

func _init() -> void:
	var file := FileAccess.open(REGISTRY, FileAccess.READ)
	if file == null:
		return
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary and parsed.get("version") == "edran-creature-registry-2":
		_data = parsed

func lookup(creature_id: String, lod: int = 0) -> Dictionary:
	if lod not in [0, 1] or Catalog.get_creature(creature_id).is_empty():
		return {}
	var entry: Dictionary = _data.get("entries", {}).get(creature_id, {})
	if entry.is_empty():
		return {}
	var model: Dictionary = _data.get("models", {}).get(entry.modelKey, {})
	var lods: Array = model.get("lods", [])
	if lods.is_empty():
		return {}
	var actual := mini(lod, lods.size() - 1)
	var result: Dictionary = lods[actual].duplicate(true)
	result.merge({"creatureId": creature_id, "family": entry.family, "modelKey": entry.modelKey,
		"source": model.source, "scale": model.scale, "sourceFrontX": model.sourceFrontX,
		"requestedLod": lod, "actualLod": actual, "boss": entry.boss}, true)
	return result

func _available(path: String) -> bool:
	return ResourceLoader.exists(path, "PackedScene")

# Availability may be injected in tests; no arbitrary paths supplied by clients.
func resolve(creature_id: String, lod: int = 0, available: Callable = Callable()) -> Dictionary:
	var requested := lookup(creature_id, lod)
	if requested.is_empty():
		return {}
	var probe := available if available.is_valid() else Callable(self, "_available")
	if bool(probe.call(requested.resourcePath)):
		return requested
	var full := lookup(creature_id, 0)
	if full.resourcePath != requested.resourcePath and bool(probe.call(full.resourcePath)):
		full.requestedLod = lod
		return full
	# Preserve the original alternate imported frost model when the special guardian is unavailable.
	if requested.modelKey == "frost_guardian":
		var model: Dictionary = _data.models.get("golem-frost", {})
		if not model.is_empty():
			var alternate: Dictionary = model.lods[0].duplicate(true)
			if bool(probe.call(alternate.resourcePath)):
				alternate.merge({"creatureId": creature_id, "family": requested.family,
					"modelKey": "golem-frost", "source": model.source, "scale": model.scale,
					"sourceFrontX": model.sourceFrontX, "requestedLod": lod, "actualLod": 0,
					"boss": false}, true)
				return alternate
	return {}

# Isolated preview only. Never adds colliders or writes to a live actor.
# A can use resolve() and its own existing Visual; do not mount both.
func build_preview(creature_id: String, lod: int = 0, available: Callable = Callable()) -> Node3D:
	var creature := Catalog.get_creature(creature_id)
	if creature.is_empty() or lod not in [0, 1]:
		return null
	var node := Node3D.new()
	node.name = "CreaturePreview"
	var record := resolve(creature_id, lod, available)
	if not record.is_empty():
		var packed := load(record.resourcePath) as PackedScene
		if packed != null:
			var instance := packed.instantiate()
			if instance is Node3D:
				node.add_child(instance)
				instance.scale *= float(record.scale)
				if record.sourceFrontX:
					instance.rotation.y -= PI / 2.0
				node.set_meta("presentation", record)
				node.set_meta("fallback", false)
				return node
			instance.free()
	var mesh := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.32
	capsule.height = 1.25
	mesh.mesh = capsule
	mesh.position.y = capsule.height * 0.5
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(creature.tint)
	mesh.material_override = material
	node.add_child(mesh)
	node.set_meta("fallback", true)
	node.set_meta("presentation", {"creatureId": creature_id, "modelKey": "placeholder"})
	return node

static func animation_player(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := animation_player(child)
		if found != null:
			return found
	return null

static func clip_name(player: AnimationPlayer, semantic: String) -> StringName:
	if player == null or semantic not in CLIPS:
		return &""
	for name in player.get_animation_list():
		var label := String(name)
		if label == semantic or label.ends_with("/" + semantic) or label.ends_with("_" + semantic):
			return name
	return &""

static func play_preview(node: Node, semantic: String) -> bool:
	var player := animation_player(node)
	var name := clip_name(player, semantic)
	if name == &"":
		return false
	player.play(name)
	return true
