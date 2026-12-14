extends RefCounted
## Positions below use the local art units of each animated node.
const FILES := {
	"skeleton-crypt":"skeleton", "skeleton-citadel":"skeleton",
	"goblin-forest":"goblin", "goblin-ash":"goblin",
	"golem-frost":"golem", "golem-abyss":"golem", "coloso-magma":"golem",
	"spider-cave":"spider", "spider-ash":"spider", "matriarca-arana":"spider",
	"dragon-ancestral":"dragon", "senor-vacio":"void"
}
const OFFSETS := {
	"skeleton":Vector3(.2,3.6,0), "goblin":Vector3(.6,3.82,0),
	"golem":Vector3(.3,4.57,0), "spider":Vector3(-4.2,6.24,0),
	"dragon":Vector3(2.05,2.31,0), "void":Vector3(-.3,5.48,0)
}

static var _scenes := {}

static func _piece(key: String) -> Node3D:
	var path := "res://assets/edran_arsenal_c/criaturas/" + key + ".glb"
	if not _scenes.has(key):
		if not ResourceLoader.exists(path):
			return null
		_scenes[key] = load(path) as PackedScene
	var scene: PackedScene = _scenes[key]
	return scene.instantiate() as Node3D if scene != null else null

static func dress(visual: Node3D, model: Node3D, asset: String, boss: bool, leader: bool, elite: bool) -> Node3D:
	if model != null and asset.begins_with("res://assets/edran_creatures/"):
		var kind := str(FILES.get(asset.get_file().get_basename(), ""))
		if not kind.is_empty():
			var joint := model.find_child("abdomen" if kind == "spider" else "head", true, false) as Node3D
			if joint != null:
				var ornament := _piece(kind)
				if ornament != null:
					joint.add_child(ornament)
					ornament.position = OFFSETS[kind]
					ornament.rotation.y = PI*.5
					ornament.scale = Vector3.ONE * 16.0
	if not boss and not leader and not elite:
		return null
	var crest := _piece("guardian" if boss else "leader")
	if crest == null:
		return null
	visual.add_child(crest)
	crest.position = Vector3(0, 2.74 if boss else 2.22, 0)
	crest.scale = Vector3.ONE * (1.33 if boss else 1.0 if leader else .78)
	return crest
