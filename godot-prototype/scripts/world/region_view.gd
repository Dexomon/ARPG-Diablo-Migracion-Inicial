extends "res://scripts/world/dungeon_view.gd"
## Reuses A's collision and reverse-BFS projection; B owns layout generation.
const RegionValidator = preload("res://scripts/region_core/region_validator.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const Bridge = preload("res://scripts/integration/region_scene_bridge.gd")
const COLORS := {
	"forest":["#394b3b","#52634e","#788a63"],
	"ash":["#78634b","#735646","#d2ad79"],
	"frost":["#5a7480","#8cabb8","#d3e5e7"],
	"citadel":["#48494f","#66666f","#b99c70"],
	"abyss":["#392f3c","#514053","#b47d69"]
}
var _gates: Dictionary = {}
var _gate_labels: Dictionary = {}
var _gate_rings: Dictionary = {}
var _level := 1

func configure(layout: Dictionary) -> bool:
	if not _layout.is_empty() or not RegionValidator.validate(layout): return false
	_layout = layout.duplicate(true)
	return true

func _ready() -> void:
	if _layout.is_empty(): return
	var palette: Array = COLORS[_layout.paletteId]
	_box(Vector3(0,-.25,0),Vector3(_layout.width*TILE,.5,_layout.height*TILE),Color(palette[0]))
	for y in range(_layout.height):
		var x := 0
		while x < _layout.width:
			if _layout.tiles[y][x] == 0:
				x += 1
				continue
			var first := x
			while x < _layout.width and _layout.tiles[y][x] == 1: x += 1
			var middle := (tile_center(Vector2i(first,y))+tile_center(Vector2i(x-1,y)))*.5
			_box(middle+Vector3(0,.85,0),Vector3((x-first)*TILE,1.7,TILE),Color(palette[1]))
			wall_bodies += 1
	for prop in _layout.props:
		_prop(prop,Color(palette[2]))
	for gate in _layout.gates:
		_gate(gate)
	update_level(_level)

func _mesh(mesh: Mesh, position: Vector3, color: Color) -> MeshInstance3D:
	var object := MeshInstance3D.new()
	object.mesh = mesh
	object.position = position
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = .9
	object.material_override = material
	add_child(object)
	return object

func _prop(prop: Dictionary, color: Color) -> void:
	var origin := position_for(prop)
	match prop.kind:
		"ice_shard","obsidian_shard","ember_stone","ore_remnant":
			var shard := CylinderMesh.new()
			shard.top_radius = 0
			shard.bottom_radius = .46
			shard.height = 1.3
			shard.radial_segments = 5
			_mesh(shard,origin+Vector3(0,.55,0),color).rotation.z = .24
		"root","fallen_branch","dry_root","broken_furniture","banner_remnant":
			var branch := BoxMesh.new()
			branch.size = Vector3(1.2,.28,.36)
			_mesh(branch,origin+Vector3(0,.1,0),color.darkened(.24)).rotation.y = float(prop.x+prop.y)*.33
		_:
			var rock := SphereMesh.new()
			rock.radius = .5
			rock.height = .72
			rock.radial_segments = 6
			rock.rings = 3
			_mesh(rock,origin+Vector3(0,.26,0),color)

func _gate(gate: Dictionary) -> void:
	var origin := position_for(gate)
	var ring := TorusMesh.new()
	ring.inner_radius = .92
	ring.outer_radius = 1.18
	_gate_rings[gate.toZone] = _mesh(ring,origin,Color("#83c4b0"))
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 28
	label.outline_size = 8
	label.pixel_size = .008
	label.position = origin + Vector3(0,1.65,0)
	add_child(label)
	_gate_labels[gate.toZone] = label
	_gates[gate.toZone] = gate.duplicate()

func update_level(level: int) -> void:
	_level = level
	for id in _gates:
		var allowed := Bridge.eligible(id,level)
		var material: StandardMaterial3D = _gate_rings[id].material_override
		material.albedo_color = Color("#75c9a4") if allowed else Color("#c77b72")
		material.emission_enabled = true
		material.emission = material.albedo_color
		var name_text: String = World.get_zone(id).name
		_gate_labels[id].text = name_text + (" · E" if allowed else " · Nv. %d" % Bridge.Catalog.get_region(id).minLevel)

func nearby(actor: Node3D) -> String:
	if not is_instance_valid(actor): return ""
	var target := ""
	var radius := 1.45
	for id in _gates:
		var distance := actor.global_position.distance_to(position_for(_gates[id]))
		if distance <= radius:
			radius = distance
			target = id
	return target
