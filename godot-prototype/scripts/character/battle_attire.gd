extends RefCounted
## Local wardrobe overlay. Only replace a complete set on the current rig.
const Look = preload("res://scripts/character/appearance.gd")
const PATH := "res://assets/edran_lineages_c/battle_attire.glb"
static var _meshes: Dictionary = {}
static var _loaded := false

static func library() -> Dictionary:
	if _loaded: return _meshes
	_loaded = true
	if ResourceLoader.exists(PATH):
		var scene := load(PATH) as PackedScene
		if scene != null:
			var source := scene.instantiate()
			for node in source.find_children("*","MeshInstance3D",true,false):
				var piece := node as MeshInstance3D
				if piece.mesh != null: _meshes[str(piece.name)] = piece.mesh
			source.free()
	if _meshes.is_empty(): push_warning("Atuendos ausentes. Se conserva la vestimenta clásica.")
	return _meshes

static func apply(pieces: Dictionary, look: Dictionary, worn: Array) -> bool:
	if Look.attire(look)=="classic": return false
	var prefix := Look.sex(look)+Look.attire(look)
	var cls: String = "paladin" if look.cls=="paladín" else look.cls
	var names := {
		"body":prefix+"Body"+str(look.build),
		"top":prefix+"Top"+cls,
		"arm":prefix+"Arm"+str(int(worn.has("pecho"))),
		"accessory":"clasp"+str(int(worn.has("amuleto")))
	}
	if Look.attire(look)=="vesper":
		names.lower = prefix+"Hem"+str(look.lower)
	var meshes := library()
	for name in names.values():
		if not meshes.has(name): return false
	for family in names:
		for part in pieces[family]:
			part.mesh = meshes[names[family]]
	return true
