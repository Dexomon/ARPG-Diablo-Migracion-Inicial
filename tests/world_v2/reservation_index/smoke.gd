extends SceneTree
const Index = preload("res://scripts/world_v2/reservation_index/reservation_index.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize()->void:
	for row in World.list_regions():
		var m:=Fixture.layout(row.id,17,row.actIndex*14+1,1)
		var idx:=Index.build(m)
		if idx.is_empty() or Index.query(idx,Rect2i(0,0,1,1)).ok or Index.query(idx,Rect2i(m.entrance.x,m.entrance.y,1,1)).ok:
			quit(1)
			return
		var free:=Index.free_cells(idx)
		if free.is_empty():
			quit(1)
			return
		var rect:=Rect2i(free.front(),Vector2i.ONE)
		if not Index.reserve_candidate(idx,"fixture/one",rect) or Index.reserve_candidate(idx,"fixture/two",rect) or Index.query(idx,rect).ok:
			quit(1)
			return
		var alternative:=Index.build(m,[],false)
		if alternative.is_empty() or not alternative.alternativeFreshPopulation or Index.free_cells(alternative).size()<free.size():
			quit(1)
			return
		var invalid:=Index.build(m,[{"id":"fixture/bad","kind":"mission","rect":Rect2i(0,0,1,1)}])
		if not invalid.is_empty():
			quit(1)
			return
	print("082B candidate smoke OK")
	quit(0)
