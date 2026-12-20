extends SceneTree

const Trails = preload("res://scripts/landscapes_c/byways.gd")
const Paths = preload("res://scripts/landscapes_c/paths.gd")
var failures := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _initialize() -> void:
	var layout := {"width":15,"height":10,"tiles":[]}
	for y in 10:
		var row := []
		for x in 15:
			row.append(0)
		layout.tiles.append(row)
	var roads := {}
	for x in range(1,15):
		Paths._connect(roads,Vector2i(x-1,1),Vector2i(x,1))
	var camp := Vector2i(7,4)
	var stops: Array[Vector2i] = [camp]
	var reserved := {camp:true,Vector2i(8,4):true}
	var before := [layout,roads,reserved].duplicate(true)
	var paths := Trails.plan(layout,roads,stops,reserved)
	check(paths == Trails.plan(layout,roads,stops,reserved),"determinism")
	check([layout,roads,reserved] == before,"input mutation")
	check(paths.has(camp) and not paths.has(Vector2i(8,4)),"reservation")
	var joins: Array[Vector2i] = []
	var mask := Paths.mask(layout,roads,[{"x":7,"y":3}])
	var baseline := Paths.mask(layout,roads,[{"x":7,"y":3}])
	Trails.paint(mask,paths)
	for p in paths:
		if roads.has(p):
			joins.append(p)
		for i in 4:
			if int(paths[p]) & (1 << i):
				var neighbor: Vector2i = p + Paths.STEPS[i]
				check((int(paths.get(neighbor,0)) & (1 << ((i+2)%4))) != 0,"one-way trail")
		var color := mask.get_pixelv(p)
		check((color.g8 >> 4) == paths[p],"trail encoding")
		color.g8 = color.g8 & 15
		check(color.is_equal_approx(baseline.get_pixelv(p)),"existing road, wall or plaza lost")
	check(joins.size()==2 and joins[0].distance_squared_to(joins[1])>=9,"independent return")
	for x in 15:
		layout.tiles[2][x] = 1
	check(Trails.plan(layout,roads,stops,reserved).is_empty(),"wall crossing")
	layout.tiles[2][7] = 0
	var narrow := Trails.plan(layout,roads,stops,reserved)
	check(narrow.size()==4,"only one exit through pass")
	stops[0] = Vector2i(7,1)
	check(Trails.plan(layout,roads,stops,reserved).is_empty(),"redundant road")
	quit(1 if failures else 0)
