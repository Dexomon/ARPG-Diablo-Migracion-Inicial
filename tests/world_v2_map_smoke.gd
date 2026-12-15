extends SceneTree
const ExplorerMap=preload("res://scripts/ui/world_v2_explorer_map.gd")
const Scene=preload("res://tools/world_v2/combat_preview.tscn")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var map:=ExplorerMap.new()
	root.add_child(map)
	var tiles:Array=[]
	for y in range(11):
		var row:Array=[]
		for x in range(11):row.append(1 if x==5 else 0)
		tiles.append(row)
	var layout:Dictionary={"width":11,"height":11,"tiles":tiles,"gates":[]}
	check(map.configure({"layout":layout},{},[],"fixture"),"configure map")
	check(map.update_marker(Vector2i(4,5)),"first valid marker")
	check(map.explored().has(Vector2i(5,5)) and not map.explored().has(Vector2i(6,5)),"wall blocks fog")
	var before:=map.inspection()
	check(not map.update_marker(Vector2i(4,5)) and map.inspection().updates==before.updates,"stationary no texture rebuild")
	check(not map.update_marker(Vector2i(-1,5)) and not map.update_marker(Vector2i(5,5)),"reject invalid floor")
	var seen:=map.explored()
	check(not map.configure({"layout":layout},{Vector2i(99,99):true},[],"invalid"),"invalid restore rejected")
	check(map.configure({"layout":layout},seen,[],"restore") and map.explored()==seen,"restore exact fog")
	map.toggle_overview()
	check(map.inspection().overview,"overview")
	map.free()
	var scene:=Scene.instantiate()
	root.add_child(scene)
	await process_frame
	check(is_instance_valid(scene._map) and scene._map.inspection().seen>0,"actual pilot map")
	var p=scene._actor
	var gate:Dictionary={}
	for g in scene._view.projection_snapshot().layout.gates:
		if g.toZone=="hub/act-0":gate=g
	var member:Dictionary=scene._view.projection_snapshot().members[0]
	p.global_position=scene._view.position_for(member)
	scene._map.update_marker(scene._view.cell_at(p.global_position))
	var old_seen:Dictionary=scene._map.explored()
	p.global_position=scene._view.position_for(gate)
	check(scene._travel_gate(),"actual hub travel")
	check(scene._explored_regions.get("f0",{})==old_seen,"stored regional fog")
	var back:Dictionary={}
	for g in scene._view.projection_snapshot().layout.gates:
		if g.toZone=="f0":back=g
	p.global_position=scene._view.position_for(back)
	check(scene._travel_gate(),"actual return")
	var restored:Dictionary=scene._map.explored()
	var contains:=true
	for cell in old_seen:
		if not restored.has(cell):contains=false
	check(contains,"region fog survives revisit")
	scene.free()
	await process_frame
	print("WORLD_V2_MAP: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
