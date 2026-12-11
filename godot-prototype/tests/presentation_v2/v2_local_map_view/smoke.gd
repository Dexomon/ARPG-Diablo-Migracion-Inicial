extends SceneTree
const Map=preload("res://scripts/presentation_v2/v2_local_map_view/projection.gd")
func _initialize()->void:
	var fixtures = JSON.parse_string(FileAccess.get_file_as_string("res://assets/edran_v2_local_map_view/fixtures.json"))
	var failures:=0
	for f in fixtures:
		var tiles:Array=[]
		for y in range(int(f.height)):
			var row:Array=[]
			row.resize(int(f.width));row.fill(0);tiles.append(row)
		var p:={"layout":{"zoneId":f.id,"width":int(f.width),"height":int(f.height),"tiles":tiles},"origin":f.origin,"tileSize":f.tileSize}
		var explored:={Vector2i(2,3):true,Vector2i(3,3):true,Vector2i(4,3):true}
		var markers:=[{"id":"gate","kind":"gate","cell":Vector2i(3,3),"status":"access_confirmed"},{"id":"secret","kind":"poi","cell":Vector2i(5,3)}]
		var world:=Vector3(float(f.origin.x)+2.5*6,0,float(f.origin.z)+3.5*6)
		for dims in [Vector2(220,220),Vector2(400,360),Vector2(640,480)]:
			var result:=Map.project(p,explored,markers,["gate","secret"],world,dims)
			if result.is_empty() or result.cells.size()!=3 or result.markers.size()!=1 or not result.has_current:failures+=1
			var hidden:=Map.project(p,explored,markers,[],world,dims)
			if hidden.is_empty() or not hidden.markers.is_empty():failures+=1
	quit(1 if failures else 0)
