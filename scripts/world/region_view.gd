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
const Population = preload("res://scripts/integration/region_population.gd")
const Presentation = preload("res://scripts/world_presentation_view/view.gd")
const Styles = preload("res://scripts/world_presentation_core/biome_style.gd")
const Detail = preload("res://scripts/world_detail/detail.gd")
const Landscape = preload("res://scripts/landscapes_c/landscape.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const SitePlanner = preload("res://scripts/open_world_content/planner.gd")
const SiteView = preload("res://scripts/discovery_view/view.gd")
const EntranceCatalog = preload("res://scripts/interior_entrance_view/catalog.gd")
const SliceLandmarks = preload("res://scripts/slice_landmark_view/view.gd")
const EntranceView = preload("res://scripts/interior_entrance_view/view.gd")
const WaypointPlacement=preload("res://scripts/waypoint_core/projection.gd")
var waypoint_placement:Dictionary={}
var site_placements: Array = []
const Roadside = preload("res://scripts/roadside_c/encounters.gd")
var encounters: Roadside
var travelers_seed := 0
var live_members: Array = []
var live_creatures: Dictionary = {}
var site_view: Node3D
var entrance_views: Dictionary = {}
var road_plan: Dictionary = {}
var detail_report: Dictionary = {}
var slice_landmark_report: Dictionary = {}
var _ground_material: ShaderMaterial
var _wall_material: ShaderMaterial
var tile_size := 6.0
var decoration: Node3D
var scenery_count := 0
var border_count := 0
var _level := 1

func configure(layout: Dictionary) -> bool:
	if not _layout.is_empty() or not RegionValidator.validate(layout): return false
	_layout = layout.duplicate(true)
	tile_size = Population.tile_size(layout.zoneId)
	return true

func _ready() -> void:
	if _layout.is_empty(): return
	var style := Styles.get_style(_layout.paletteId)
	var palette: Array = [style.groundColor,style.wallColor,style.ambientColor]
	site_placements = SitePlanner.plan(_layout,Sites.list_for_zone(_layout.zoneId))
	site_view = SiteView.new()
	add_child(site_view)
	if not site_view.build(site_placements,tile_size,Vector3(-_layout.width*tile_size/2,0,-_layout.height*tile_size/2)):
		site_placements.clear()
	# Reserve the real stone before landmarks/decorations are placed.
	var road_targets:Array=site_placements.duplicate(true)
	if _layout.zoneId in ["f0","f1","f2","f3","f4"]:
		waypoint_placement=WaypointPlacement.project_region(_layout,site_placements)
		if not waypoint_placement.is_empty():road_targets.append(waypoint_placement.cell)
	road_plan = Detail.road_plan(_layout,road_targets)
	var landscape: Landscape
	if Landscape.supports(_layout.zoneId):
		landscape = Landscape.new()
		landscape.prepare(_layout,tile_size,road_plan,[_layout.entrance])
		_ground_material = landscape.ground
		_wall_material = landscape.walls
		add_child(landscape)
	else:
		var accent := Color(Detail.KIT[_layout.paletteId][2])
		_ground_material = Detail.material(_layout,tile_size,Color(palette[0]),accent,road_plan,false)
		_wall_material = Detail.material(_layout,tile_size,Color(palette[1]).darkened(.3),accent,{},true)
	_box(Vector3(0,-.25,0),Vector3(_layout.width*tile_size,.5,_layout.height*tile_size),Color(palette[0]))
	for y in range(_layout.height):
		var x := 0
		while x < _layout.width:
			if _layout.tiles[y][x] == 0:
				x += 1
				continue
			var first := x
			while x < _layout.width and _layout.tiles[y][x] == 1: x += 1
			var middle := (tile_center(Vector2i(first,y))+tile_center(Vector2i(x-1,y)))*.5
			_box(middle+Vector3(0,.85,0),Vector3((x-first)*tile_size,1.7,tile_size),Color(palette[1]))
			wall_bodies += 1
	decoration = Presentation.new()
	add_child(decoration)
	if not decoration.build(_layout,{"tileSize":tile_size,"origin":Vector3(-_layout.width*tile_size/2,0,-_layout.height*tile_size/2)}):
		for prop in _layout.props: _prop(prop,Color(palette[2]))
	var art := Node3D.new()
	art.name = "DetailedBiome"
	add_child(art)
	var preserved := site_placements.duplicate(true)
	# Reserve projected roaming pack cells before scenery/landmarks.
	var roster: Array = live_members if not live_members.is_empty() else Population.compose(_layout)
	for member in roster:
		if member.id != member.baseId:
			var cell := {"x":member.x,"y":member.y}
			if cell not in preserved: preserved.append(cell)
	if not waypoint_placement.is_empty():
		# Also reserve adjacent tiles so no small scenery obscures the stone.
		var p:=Vector2i(waypoint_placement.cell.x,waypoint_placement.cell.y)
		for d in [Vector2i.ZERO,Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			preserved.append({"x":p.x+d.x,"y":p.y+d.y})
	var planned := SliceLandmarks.plan(_layout)
	if not planned.is_empty():
		var blocked: Array[Vector2i] = []
		for cell in _layout.gates+_layout.spawns+_layout.props+[_layout.entrance]+preserved:
			var point:=Vector2i(cell.x,cell.y)
			if point not in blocked: blocked.append(point)
		for cell in road_plan:
			if cell not in blocked: blocked.append(cell)
		if blocked.size()<=512:
			var landmarks := SliceLandmarks.new()
			add_child(landmarks)
			if landmarks.build(_layout,planned,{"origin":Vector3(-_layout.width*tile_size/2,0,-_layout.height*tile_size/2),"tileSize":tile_size,"protectedCells":blocked}):
				slice_landmark_report=landmarks.inspection()
				for piece in slice_landmark_report.pieces:
					var footprint: Rect2i = piece.footprint
					for y in range(footprint.position.y,footprint.end.y):
						for x in range(footprint.position.x,footprint.end.x): preserved.append({"x":x,"y":y})
			else: landmarks.queue_free()
	detail_report = Detail.build(art,_layout,tile_size,road_plan,preserved)
	if detail_report.is_empty():
		_add_scenery(Color(palette[2]),Color(palette[0]))
		_add_border(Color(palette[1]),Color(palette[2]))
	else:
		scenery_count = detail_report.groundCount
		border_count = detail_report.borderCount
	if landscape != null:
		landscape.populate_region(_layout,tile_size,preserved,detail_report.get("positions",[]),
			live_members,live_creatures,travelers_seed)
		encounters = landscape.encounters
		live_members = []
		live_creatures = {}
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
	var canonical := World.get_gate(_layout.zoneId,gate.toZone)
	var entrance := EntranceView.new()
	add_child(entrance)
	if entrance.build(canonical,EntranceCatalog.biome_for_gate(canonical),tile_size,origin):
		entrance_views[gate.toZone] = entrance
	else:
		entrance.queue_free()

func update_level(level: int) -> void:
	_level = level
	for id in _gates:
		var allowed := Bridge.eligible(id,level)
		if entrance_views.has(id): entrance_views[id].set_available(allowed,"accessible" if allowed else "level_required")
		var material: StandardMaterial3D = _gate_rings[id].material_override
		material.albedo_color = Color("#75c9a4") if allowed else Color("#c77b72")
		material.emission_enabled = true
		material.emission = material.albedo_color
		material.emission_energy_multiplier = 1.65 if allowed else 0.55
		var name_text: String = World.display_name(id)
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

func dimensions_m() -> Vector2:
	return Vector2(_layout.width,_layout.height)*tile_size

func tile_center(cell: Vector2i) -> Vector3:
	return Vector3((cell.x+.5-_layout.width*.5)*tile_size,0,(cell.y+.5-_layout.height*.5)*tile_size)

func cell_at(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x/tile_size+_layout.width*.5),floori(pos.z/tile_size+_layout.height*.5))

func position_for_member(member: Dictionary) -> Vector3:
	return position_for(member)+Vector3(member.offsetX,0,member.offsetZ)

## Deterministic surface detail; no colliders in open paths, no gameplay IDs.
func _add_scenery(accent: Color, ground: Color) -> void:
	var reserved := {}
	for p in _layout.spawns+_layout.gates+_layout.props+[_layout.entrance]+site_placements:
		reserved[Vector2i(p.x,p.y)] = true
	if not waypoint_placement.is_empty():
		var cell:=Vector2i(waypoint_placement.cell.x,waypoint_placement.cell.y)
		for d in [Vector2i.ZERO,Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:reserved[cell+d]=true
	var rng := RandomNumberGenerator.new()
	rng.seed = _layout.seed ^ 0xFEDCA
	var transforms: Array[Transform3D] = []
	var colors: Array[Color] = []
	for y in range(1,_layout.height-1):
		for x in range(1,_layout.width-1):
			if _layout.tiles[y][x] != 0 or reserved.has(Vector2i(x,y)): continue
			if rng.randf() > .35: continue
			for i in range(3):
				var pos := tile_center(Vector2i(x,y))+Vector3(rng.randf_range(-.42,.42)*tile_size,.025,rng.randf_range(-.42,.42)*tile_size)
				transforms.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3(rng.randf_range(.4,1.4),.04,rng.randf_range(.3,1.0))),pos))
				colors.append(ground.lerp(accent,rng.randf_range(.05,.32)))
	var mesh := BoxMesh.new()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	mesh.material = material
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.use_colors = true
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for i in range(transforms.size()):
		batch.set_instance_transform(i,transforms[i])
		batch.set_instance_color(i,colors[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = batch
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	scenery_count = transforms.size()

## Vertical silhouettes placed inside existing solid terrain. The wall collision
## remains authoritative; nothing new blocks a gate, spawn or open route.
func _add_border(wall: Color, accent: Color) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = _layout.seed ^ 0x13579
	var tops: Array[Transform3D] = []
	var bases: Array[Transform3D] = []
	for y in range(1,_layout.height-1):
		for x in range(1,_layout.width-1):
			var cell := Vector2i(x,y)
			if walkable(cell) or not STEPS.any(func(step): return walkable(cell+step)): continue
			if rng.randf() > .48: continue
			var pos := tile_center(cell)+Vector3(rng.randf_range(-.18,.18)*tile_size,0,rng.randf_range(-.18,.18)*tile_size)
			var height := rng.randf_range(2.0,4.0)
			var width := rng.randf_range(1.2,2.5)
			var basis := Basis(Vector3.UP,rng.randf()*TAU)
			if _layout.paletteId == "forest":
				bases.append(Transform3D(basis.scaled_local(Vector3(.48,2.5,.48)),pos+Vector3(0,2,0)))
				tops.append(Transform3D(basis.scaled_local(Vector3(width,height,width)),pos+Vector3(0,2.4+height*.5,0)))
			else:
				tops.append(Transform3D(basis.scaled_local(Vector3(width,height,width)),pos+Vector3(0,1.2+height*.5,0)))
	var spike := CylinderMesh.new()
	spike.top_radius = .08 if _layout.paletteId != "citadel" else .5
	spike.bottom_radius = .5
	spike.height = 1
	spike.radial_segments = 5 if _layout.paletteId != "citadel" else 4
	_batch_border(spike,tops,wall.lerp(accent,.35))
	if not bases.is_empty():
		var trunk := CylinderMesh.new()
		trunk.top_radius = .35
		trunk.bottom_radius = .5
		trunk.height = 1
		trunk.radial_segments = 5
		_batch_border(trunk,bases,Color("#574534"))
	border_count = tops.size()

func _batch_border(mesh: PrimitiveMesh, transforms: Array[Transform3D], color: Color) -> void:
	if transforms.is_empty(): return
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = .95
	mesh.material = material
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for i in range(transforms.size()):
		batch.set_instance_transform(i,transforms[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = batch
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

## The landscape draws sloping banks instead of the rectangular collision proxies.
func _box(pos: Vector3, size: Vector3, color: Color) -> void:
	super._box(pos,size,color)
	var body := get_child(get_child_count()-1)
	var visual := body.get_child(1) as MeshInstance3D
	if visual != null:
		visual.material_override = _ground_material if pos.y < 0 else _wall_material
		if pos.y >= 0 and Landscape.supports(_layout.zoneId):
			visual.hide()
