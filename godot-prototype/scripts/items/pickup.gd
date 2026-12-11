extends Node3D
const Symbols = preload("res://scripts/ui/item_symbols.gd")
const Item = preload("res://scripts/items/item.gd")
var payload: Dictionary = {}
var collected: bool = false
var display_name: String = ""
var art_identity:Dictionary = {}
var art:Sprite3D
static var _shared_mesh:SphereMesh
static var _shared_material:StandardMaterial3D

func _ready() -> void:
	var mesh := MeshInstance3D.new()
	if _shared_mesh==null:
		_shared_mesh=SphereMesh.new()
		_shared_mesh.radius=.24
		_shared_mesh.height=.48
		_shared_material=StandardMaterial3D.new()
		_shared_material.albedo_color=Color("#e3bc65")
		_shared_material.emission_enabled=true
		_shared_material.emission=Color("#b37b28")
	mesh.mesh=_shared_mesh
	mesh.material_override=_shared_material
	mesh.position.y = 0.35
	add_child(mesh)
	var texture:=Symbols.new().item_icon(payload,art_identity)
	if texture!=null:
		art=Sprite3D.new()
		art.texture=texture
		art.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		art.pixel_size=.006
		art.position.y=.67
		art.no_depth_test=false
		art.shaded=false
		add_child(art)
	var caption := Label3D.new()
	caption.text = display_name if not display_name.is_empty() else Item.label(payload)
	caption.position.y = 1.15 if art!=null else .9
	caption.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	caption.font_size = 26
	add_child(caption)
	add_to_group("interactables")

func available() -> bool:
	return not collected

func interact(inventory, actor_position: Vector3) -> bool:
	if collected or global_position.distance_to(actor_position) > 2.0:
		return false
	if not inventory.add(payload):
		return false
	collected = true
	hide()
	queue_free()
	return true
