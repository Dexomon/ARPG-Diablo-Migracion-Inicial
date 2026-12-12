extends SceneTree
const View=preload("res://scripts/world/region_v2_view.gd")
const Fixture=preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Reservations=preload("res://scripts/world_v2/reservation_index/reservation_index.gd")
const Scenery=preload("res://scripts/integration/world_v2_scenery.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	for act in range(5):
		var raw:=Fixture.layout("f"+str(act),42,act*14+1,0)
		var view:=View.new()
		check(view.configure_v2(raw),"canonical configure")
		var projection:=view.projection_snapshot()
		var plan:=Scenery.plan(raw,projection)
		check(not plan.is_empty() and plan==Scenery.plan(raw,projection),"deterministic plan")
		if plan.is_empty():view.free();continue
		var index:=Reservations.build(raw,[],true)
		var rects:Array[Rect2i]=[]
		var safe:=true
		for prop in plan.props:
			if not Reservations.query(index,prop.rect).ok or rects.any(func(rect):return rect.intersects(prop.rect)):safe=false
			rects.append(prop.rect)
		for surface in plan.surfaces:
			if not Reservations.query(index,Rect2i(surface.cell,Vector2i.ONE)).ok:safe=false
		check(safe and plan.props.size()<=36 and plan.surfaces.size()<=72,"reserved geometry unchanged")
		root.add_child(view)
		var art:=view.get_node_or_null("WorldV2Scenery")
		var stats:=view.scenery_inspection()
		check(is_instance_valid(art) and stats.props>0 and stats.surfaces>0 and stats.batches>0,"actual batched art")
		check(is_instance_valid(art) and art.find_children("*","CollisionObject3D",true,false).is_empty() and view.projection_snapshot()==projection,"no new collision or authority")
		view.free()
		await process_frame
	print("WORLD_V2_SCENERY: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
