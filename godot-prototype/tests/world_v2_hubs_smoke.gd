extends SceneTree
const View=preload("res://scripts/world/region_v2_view.gd")
const Hubs=preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
const World=preload("res://scripts/world_v2/world_catalog.gd")
const HubProjection=preload("res://scripts/integration/world_v2_hub_projection.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	for row in World.list_hubs():
		for seed in [0,42,4294967295]:
			var raw:=Hubs.generate_hub(row.id,seed)
			var p:=HubProjection.project(raw)
			check(p.get("ok",false) and p.safeHub and p.members.is_empty() and p.creatures.is_empty(),"canonical safe hub "+row.id)
			check(HubProjection.project(raw,"town").is_empty() and HubProjection.project(raw,"invalid").is_empty(),"external boundary refused")
			var tampered:=raw.duplicate(true)
			tampered.entrance.x+=1
			check(HubProjection.project(tampered).is_empty(),"tampered layout refused")
			var view:=View.new()
			if not view.configure_v2(raw,row.entryZone):
				check(false,"physical hub configured")
				view.free()
				continue
			root.add_child(view)
			var a:Dictionary=view.projection_snapshot().arrival
			var cell:=Vector2i(a.x,a.y)
			check(view.walkable(cell) and view.cell_at(view.arrival_position())==cell,"reciprocal physical arrival")
			check(view.distance_tiles(cell,Vector2i(raw.waypoint.x,raw.waypoint.y))>=0,"waypoint accessible")
			check(view.inspection().built and view.inspection().candidateMembers==0 and view.get_node_or_null("CandidateMemberMarkers")==null,"no enemy preview")
			view.free()
			await process_frame
	print("WORLD_V2_HUBS: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
