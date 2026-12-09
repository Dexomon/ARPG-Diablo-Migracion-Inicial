extends SceneTree
const Nav=preload("res://scripts/waypoint_core/navigation.gd")
const Project=preload("res://scripts/waypoint_core/projection.gd")
const Generator=preload("res://scripts/region_core/region_generator.gd")
const Planner=preload("res://scripts/open_world_content/planner.gd")
const Sites=preload("res://scripts/open_world_content/catalog.gd")
const Catalog=preload("res://scripts/region_core/region_catalog.gd")
var checks:=0
var misses:=0
func check(ok:bool)->void:
	checks+=1
	if not ok:misses+=1
func _initialize()->void:
	for z in ["f0","f1","f2","f3","f4"]:
		var meta:=Catalog.get_region(z)
		for seed in range(20):
			var layout:=Generator.generate(z,seed,meta.minLevel,0)
			var sites:=Planner.plan(layout,Sites.list_for_zone(z))
			var stone:=Project.project_region(layout,sites)
			check(not stone.is_empty())
			if stone.is_empty():continue
			var target:=Vector2i(stone.cell.x,stone.cell.y)
			var nav:=Nav.new()
			check(nav.configure(layout,target))
			var start:=Vector2i(layout.entrance.x,layout.entrance.y)
			var path:=nav.path(start)
			check(not path.is_empty() and path[0]==start and path[-1]==target)
			check(nav.distance_m(start,9)==(path.size()-1)*9)
			for i in range(1,path.size()):
				check(layout.tiles[path[i].y][path[i].x]==0 and (path[i]-path[i-1]).length_squared()==1 and nav.distances[path[i]]==nav.distances[path[i-1]]-1)
			check(nav.path(Vector2i(-1,-1)).is_empty())
	print("WAYPOINT_NAVIGATION: ",checks-misses,"/",checks,"; 100 generated field layouts")
	quit(int(misses>0))
