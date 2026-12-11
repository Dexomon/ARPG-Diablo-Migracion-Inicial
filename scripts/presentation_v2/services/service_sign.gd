extends RefCounted
## Original visual marker, not a shop, interaction or NPC authority.
const Services = preload("res://scripts/interior_core/service_catalog.gd")
const ROOT := "res://assets/edran_world_v2/services/"
const LABELS := {"herrero-equipment":"Herrero","mercader-shop":"Mercader","joyero-gems":"Joyero","tablon-quests":"Tablón","mapa-routes":"Mapa"}
const MaterialKit = preload("res://scripts/world_texture_presentation/world_materials.gd")
var _materials = MaterialKit.new()
func describe(id: String, biome: String) -> Dictionary:
	if not LABELS.has(id) or Services.get_service(id).is_empty() or biome not in MaterialKit.BIOMES: return {}
	return {"serviceId":id,"label":LABELS[id],"iconPath":ROOT+id+".svg","biome":biome,
		"footprint":Vector2(1.2,0.35),"height":2.4,"pivot":"ground_center"}

func build(id: String, biome: String, reduced: bool = false) -> Node3D:
	var row := describe(id,biome)
	if row.is_empty(): return null
	var root := Node3D.new()
	root.name = "ServiceSign"
	var post := MeshInstance3D.new()
	var timber := BoxMesh.new()
	timber.size = Vector3(0.18,2.05,0.18)
	post.mesh = timber
	post.position.y = 1.025
	post.material_override = _materials.resolve("wood",biome,not reduced).material
	root.add_child(post)
	var board := MeshInstance3D.new()
	var plaque := BoxMesh.new()
	plaque.size = Vector3(1.2,0.9,0.14)
	board.mesh = plaque
	board.position = Vector3(0,1.95,0)
	board.material_override = _materials.resolve("wood",biome,not reduced).material
	root.add_child(board)
	var icon: Texture2D = null
	if ResourceLoader.exists(row.iconPath,"Texture2D"): icon = load(row.iconPath) as Texture2D
	if icon != null:
		var sprite := Sprite3D.new()
		sprite.texture = icon
		sprite.pixel_size = 0.010
		sprite.position = Vector3(0,1.95,0.08)
		root.add_child(sprite)
	var label := Label3D.new()
	label.text = row.label
	label.font_size = 38
	label.pixel_size = 0.006
	label.outline_size = 6
	label.position = Vector3(0,1.40,0.10)
	root.add_child(label)
	root.set_meta("serviceId",id)
	root.set_meta("iconFallback",icon==null)
	return root
func clear() -> void:
	_materials.clear()
