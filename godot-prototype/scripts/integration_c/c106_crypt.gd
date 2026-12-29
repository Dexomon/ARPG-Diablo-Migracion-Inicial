extends "res://scripts/integration_c/c105_view.gd"
## Geometry, collision and pursuit use the same inherited DungeonView grid.
const Detail = preload("res://scripts/world_detail/detail.gd")
var _tips: Array[Vector2i] = []

func open_visit(seed: int, level: int, difficulty: int, run_id: String, battle) -> Dictionary:
	var prepared := Forest.prepare(Forest.PILOT,seed,level,difficulty,run_id,battle)
	if prepared.is_empty(): return {}
	if not configure_forest(prepared.plan,seed,level,difficulty):
		return {}
	for branch in prepared.plan.branches:
		var tip: Dictionary = branch.cells.back()
		_tips.append(Vector2i(tip.x,tip.y))
	return {"layout":map_snapshot(),"profiles":prepared.profiles,"run":prepared.run,
		"hint":prepared.plan.objective.prompt}

func _ready() -> void:
	super._ready()
	if _layout.is_empty(): return
	var area := {"width":_layout.width,"height":_layout.height,"paletteId":"forest"}
	var floor_mat := Detail.material(area,TILE,Color("#514f37"),Color("#576842"),{},false)
	var wall_mat := Detail.material(area,TILE,Color("#38413d"),Color("#78806a"),{},true)
	for body in get_children():
		if body is StaticBody3D:
			for part in body.get_children():
				if part is MeshInstance3D:
					part.material_override = wall_mat if body.position.y > 0 else floor_mat
	var wood := Detail.prop_material("forest_oak","forest")
	var ember := StandardMaterial3D.new()
	ember.albedo_color = Color("#ffe2a0")
	ember.emission_enabled = true
	ember.emission = Color("#ffa347")
	ember.emission_energy_multiplier = 1.85
	# Low relief only. The recesses stay walkable and carry no pickup or trigger.
	for cell in _tips:
		_niche(cell,wood,ember)

func _niche(cell: Vector2i, wood: Material, ember: Material) -> void:
	var axis := Vector2i.ZERO
	for step in STEPS:
		if not walkable(cell+step):
			axis = step
			break
	if axis == Vector2i.ZERO: return
	var normal := Vector3(axis.x,0,axis.y)
	var tangent := Vector3(-normal.z,0,normal.x)
	var at := tile_center(cell)+normal*(TILE*.5-.12)
	var rng := RandomNumberGenerator.new()
	rng.seed = _layout.seed+cell.x*127+cell.y
	# Intertwined roots framing the amber on the wall.
	var roots := SurfaceTool.new()
	roots.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in [-1,1]:
		var previous: Vector3 = at + tangent*side*rng.randf_range(.61,.97)
		for i in range(1,8):
			var t := i/7.0
			var gap := .26+.52*absf(2.0*t-1.0)
			var point: Vector3 = at+tangent*side*(gap+rng.randf_range(-.08,.08))+Vector3.UP*(t*1.96)
			var width := .14-.06*t
			for edge in 6:
				var a := tangent.rotated(Vector3.UP,edge*TAU/6.0)*width
				var b := a.rotated(Vector3.UP,TAU/6.0)
				for vertex in [previous+a,point+a,previous+b,previous+b,point+a,point+b]:
					roots.set_color(Color("#795438"))
					roots.add_vertex(vertex)
			previous = point
	roots.generate_normals()
	var knot := MeshInstance3D.new()
	knot.mesh = roots.commit()
	knot.material_override = wood
	add_child(knot)
	var stone := MeshInstance3D.new()
	var gem := SphereMesh.new()
	gem.radial_segments = 6
	gem.rings = 3
	gem.radius = .15
	gem.height = .48
	stone.mesh = gem
	stone.position = at+Vector3.UP*.98
	stone.material_override = ember
	add_child(stone)
	var lamp := OmniLight3D.new()
	lamp.position = stone.position-normal*.32
	lamp.light_color = Color("#ffb96c")
	lamp.light_energy = 1.4
	lamp.omni_range = 4.0
	add_child(lamp)
