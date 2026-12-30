extends RefCounted
## Geometry only. The original doll owns its transforms, sockets and dye materials.
const PATH := "res://assets/edran_lineages_c/heroines.glb"
static var _library: Dictionary = {}
static var _loaded := false

static func library() -> Dictionary:
	if _loaded: return _library
	_loaded = true
	if ResourceLoader.exists(PATH):
		var scene := load(PATH) as PackedScene
		if scene != null:
			var source := scene.instantiate()
			for node in source.find_children("*","MeshInstance3D",true,false):
				var part := node as MeshInstance3D
				if part.mesh != null: _library[str(part.name)] = part.mesh
			source.free()
	if _library.is_empty(): push_warning("Falta el vestuario femenino. Se conserva el modelo base.")
	return _library

static func apply(pieces: Dictionary, look: Dictionary, outfit: Dictionary, key: String, chest: bool) -> void:
	var cls: String = "paladin" if look.cls=="paladín" else look.cls
	var meshes := library()
	var names := {
		"face":key+"Face"+str(look.face),
		"body":"tunic"+str(look.build),
		"lower":"hem"+str(outfit.lower),
		"accessory":"detail"+str(outfit.accessory),
		"arm":cls+"Sleeve"+str(int(chest)),
		"top":cls+"Coat"+str(outfit.top)
	}
	if key=="human" and outfit.haircut<4:
		names.haircut = "cut"+str(outfit.haircut)
	# Missing parts leave the corresponding equipped or racial mesh intact.
	for family in names:
		if meshes.has(names[family]):
			for part in pieces[family]:
				part.mesh = meshes[names[family]]
