extends Node3D
const Rewards = preload("res://scripts/items/rewards.gd")
var opened: bool = false
var chest_id: String = "arena_cache"
var caption: Label3D
# Provider is injected before scene entry; cache on first interaction, even with a full bag.
var payload_provider: Callable
var _cached_payload: Dictionary = {}

func _ready() -> void:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = Vector3(0.9, 0.5, 0.6)
	mesh.mesh = box
	mesh.position.y = 0.25
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#765031")
	mesh.material_override = mat
	add_child(mesh)
	caption = Label3D.new()
	caption.text = "Cofre · E"
	caption.position.y = 0.9
	caption.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(caption)
	add_to_group("interactables")

func available() -> bool:
	return not opened

func interact(inventory, actor_position: Vector3) -> bool:
	if opened or global_position.distance_to(actor_position) > 2.0:
		return false
	if _cached_payload.is_empty():
		_cached_payload = payload_provider.call() if payload_provider.is_valid() else Rewards.chest_drop(chest_id)
	if _cached_payload.is_empty() or not inventory.add(_cached_payload):
		return false
	opened = true
	caption.text = "Cofre abierto"
	return true
