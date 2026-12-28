extends RefCounted
const Graphics = preload("res://scripts/landscapes_c/graphics.gd")
## Vertex-painted structures. Cache by biome and finish, never by instance.
const Palette = preload("res://scripts/world_texture_presentation/world_materials.gd")
const Finish = preload("res://scripts/world_detail/architecture.gdshader")
enum Kind { FLAT, STONE, WOOD, ROOF, HOUSE, INSTANCED }
static var palette := Palette.new()
static var _finishes := {}

static func material(kind: int, act: int = 0) -> ShaderMaterial:
	var key := Vector2i(kind,act)
	if _finishes.has(key):
		return _finishes[key]
	var mat := ShaderMaterial.new()
	mat.shader = Finish
	mat.set_shader_parameter("kind", kind)
	var spans := Vector3.ONE
	var available := true
	for i in 3:
		var surface: String = ["stone","wood","roof"][i]
		var row := palette.resolve(surface,Palette.BIOMES[act])
		var base: StandardMaterial3D = row.material
		spans[i] = row.tileMeters
		if base.normal_enabled:
			mat.set_shader_parameter(surface+"_map",base.normal_texture)
		else:
			available = false
	mat.set_shader_parameter("tile_metres",spans)
	mat.set_shader_parameter("relief_enabled",available)
	Graphics.watch(mat)
	_finishes[key] = mat
	return mat

static func finish_part(part: MeshInstance3D) -> void:
	var key := String(part.name)
	var kind := Kind.FLAT
	if key in ["i0","i1","i2","i3"] or key.begins_with("Home"):
		kind = Kind.HOUSE
	elif key in ["Plaza","Chamber","South","ruins","crypt","caverns"]:
		kind = Kind.STONE
	else:
		for prefix in ["Bastion","Wall","Watch","pillar","altar","forge"]:
			if key.begins_with(prefix):
				kind = Kind.STONE
		for prefix in ["table","bench","board","shelf","barrel","rack","crate","counter"]:
			if key.begins_with(prefix):
				kind = Kind.WOOD
	# Leave material_override available for the runtime camera cutaway.
	if kind != Kind.FLAT and part.mesh != null and part.mesh.get_surface_count() == 1:
		part.set_surface_override_material(0,material(kind))
