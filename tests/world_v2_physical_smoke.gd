extends SceneTree
const View=preload("res://scripts/world/region_v2_view.gd")
const Fixture=preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World=preload("res://scripts/world_v2/world_catalog.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var seen:Dictionary={}
	for row in World.list_regions():
		if seen.has(row.actIndex):continue
		seen[row.actIndex]=true
		var raw:=Fixture.layout(row.id,42,int(row.actIndex)*14+1,0)
		var v:=View.new()
		check(not v.configure(raw),"v1 entrypoint rejected")
		if not v.configure_v2(raw):
			check(false,"canonical V2 configure "+row.id)
			v.free()
			continue
		check(true,"configured "+row.id)
		root.add_child(v)
		var info:=v.inspection()
		check(info.built and info.wallRects>0 and not info.runtimeEnabled,"physical candidate")
		var cover:Dictionary={}
		var overlaps:=0
		for rect in v._walls:
			for y in range(rect.position.y,rect.end.y):
				for x in range(rect.position.x,rect.end.x):
					var cell:=Vector2i(x,y)
					if cover.has(cell) or raw.tiles[y][x]!=1:overlaps+=1
					cover[cell]=true
		check(overlaps==0 and cover.size()==raw.width*raw.height-raw.metrics.floorCount,"exact wall rectangle coverage")
		var start:=Vector2i(raw.entrance.x,raw.entrance.y)
		check(v.cell_at(v.tile_center(start))==start and v.walkable(start),"coordinate roundtrip")
		check(v.cell_at(v.arrival_position())==start,"arrival")
		for gate in raw.gates:
			check(v.distance_tiles(start,Vector2i(gate.x,gate.y))>=0,"gate reachable "+gate.toZone)
		await physics_frame
		await physics_frame
		var space:=v.get_world_3d().direct_space_state
		var wall:=v.tile_center(Vector2i.ZERO)
		var open:=v.tile_center(start)
		var hit_wall:=space.intersect_ray(PhysicsRayQueryParameters3D.create(wall+Vector3(0,4,0),wall+Vector3(0,.3,0),1))
		var hit_open:=space.intersect_ray(PhysicsRayQueryParameters3D.create(open+Vector3(0,4,0),open+Vector3(0,.3,0),1))
		var hit_floor:=space.intersect_ray(PhysicsRayQueryParameters3D.create(open+Vector3(0,4,0),open-Vector3(0,.6,0),1))
		check(not hit_wall.is_empty() and hit_open.is_empty() and not hit_floor.is_empty(),"actual wall and floor raycasts")
		v.free()
		await physics_frame
	check(seen.size()==5,"all five acts")
	print("WORLD_V2_PHYSICAL: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
