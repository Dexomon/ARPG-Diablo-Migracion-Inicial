extends Node3D
## Physical projection of the immutable DungeonGenerator layout.
const Validator = preload("res://scripts/dungeons/dungeon_validator.gd")
const TILE := 3.0
const STEPS := [Vector2i(1,0),Vector2i(0,1),Vector2i(-1,0),Vector2i(0,-1)]
var _layout: Dictionary = {}
var _distances: Dictionary = {}
var _goal := Vector2i(-1,-1)
var wall_bodies := 0

func configure(layout: Dictionary) -> bool:
	if not _layout.is_empty() or not Validator.validate(layout): return false
	_layout = layout.duplicate(true)
	return true

func _ready() -> void:
	if _layout.is_empty(): return
	var palette: Dictionary = {"crypt":[Color("#494942"),Color("#68625c")],"ruins":[Color("#55483c"),Color("#8b7963")],"caverns":[Color("#3f4948"),Color("#596968")]}
	var colors: Array = palette[_layout.activityId]
	_box(Vector3(0,-.25,0),Vector3(_layout.width*TILE,.5,_layout.height*TILE),colors[0])
	# Merge contiguous wall tiles in each row. Floor paths are exactly the
	# open cells, without thousands of individual rigid bodies.
	for y in range(_layout.height):
		var x := 0
		while x < _layout.width:
			if _layout.tiles[y][x] == 0:
				x += 1
				continue
			var start := x
			while x < _layout.width and _layout.tiles[y][x] == 1:
				x += 1
			var first := tile_center(Vector2i(start,y))
			var last := tile_center(Vector2i(x-1,y))
			_box((first+last)*.5+Vector3(0,1,0),Vector3((x-start)*TILE,2.0,TILE),colors[1])
			wall_bodies += 1

func _box(pos: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	body.position = pos
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	var instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	instance.material_override = material
	body.add_child(instance)
	add_child(body)

func tile_center(cell: Vector2i) -> Vector3:
	return Vector3((cell.x + .5 - _layout.width*.5)*TILE,0,(cell.y + .5 - _layout.height*.5)*TILE)

func position_for(point: Dictionary) -> Vector3:
	return tile_center(Vector2i(point.x,point.y))+Vector3(0,.1,0)

func cell_at(pos: Vector3) -> Vector2i:
	return Vector2i(floori(pos.x/TILE + _layout.width*.5),floori(pos.z/TILE + _layout.height*.5))

func walkable(cell: Vector2i) -> bool:
	return not _layout.is_empty() and cell.x >= 0 and cell.y >= 0 and cell.x < _layout.width and cell.y < _layout.height and _layout.tiles[cell.y][cell.x] == 0

# Reverse BFS, shared by all enemies and rebuilt only if player changes tile.
func _rebuild_field(goal: Vector2i) -> void:
	if goal == _goal: return
	_goal = goal
	_distances.clear()
	if not walkable(goal): return
	var queue: Array[Vector2i] = [goal]
	_distances[goal] = 0
	var index := 0
	while index < queue.size():
		var cell := queue[index]
		index += 1
		for step in STEPS:
			var next: Vector2i = cell + step
			if walkable(next) and not _distances.has(next):
				_distances[next] = _distances[cell]+1
				queue.append(next)

func next_waypoint(from_pos: Vector3, target_pos: Vector3) -> Vector3:
	var from_cell := cell_at(from_pos)
	var target_cell := cell_at(target_pos)
	_rebuild_field(target_cell)
	if not _distances.has(from_cell): return from_pos
	if from_cell == target_cell: return target_pos
	var current_distance: int = _distances[from_cell]
	for step in STEPS:
		var next: Vector2i = from_cell+step
		if _distances.get(next,2147483647) >= current_distance: continue
		var center := tile_center(from_cell)
		# Move onto corridor centerline before crossing corners. Avoid
		# diagonal wall clipping for the larger boss capsule.
		if step.x != 0 and absf(from_pos.z-center.z) > .2:
			return Vector3(from_pos.x,from_pos.y,center.z)
		if step.y != 0 and absf(from_pos.x-center.x) > .2:
			return Vector3(center.x,from_pos.y,from_pos.z)
		var waypoint := tile_center(next)
		waypoint.y = from_pos.y
		return waypoint
	return from_pos

func distance_tiles(from_cell: Vector2i, to_cell: Vector2i) -> int:
	_rebuild_field(to_cell)
	return _distances.get(from_cell,-1)

func map_snapshot() -> Dictionary:
	return _layout.duplicate(true)
