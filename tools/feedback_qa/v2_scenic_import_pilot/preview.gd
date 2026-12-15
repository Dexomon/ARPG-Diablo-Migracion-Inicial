extends SceneTree
const Pilot=preload("res://scripts/presentation_v2/v2_scenic_import_pilot/pilot.gd")
const Scenic=preload("res://scripts/presentation_v2/world_v2_scenic_adapter/adapter.gd")
func _initialize()->void:call_deferred("_run")
func _run()->void:
	if "--edran-scenic-preview" not in OS.get_cmdline_user_args():quit(2);return
	var fixture=load("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
	var view_script=load("res://scripts/world/region_v2_view.gd")
	var reservations=load("res://scripts/world_v2/reservation_index/reservation_index.gd")
	if fixture==null or view_script==null or reservations==null:print("BLOCKED: A/B integration missing");quit(2);return
	var failures:=0
	for act in range(5):
		var raw:Dictionary=fixture.layout("f"+str(act),42,act*14+1,0)
		var index:Dictionary=reservations.build(raw,[],true)
		if index.is_empty():failures+=1;continue
		var view=view_script.new()
		if not view.configure_v2(raw):view.free();failures+=1;continue
		root.add_child(view)
		var projection:Dictionary=view.projection_snapshot()
		var free:Array=Array(reservations.free_cells(index))
		var approved:Dictionary={}
		# Explicit approval is fixture-only, all cells from canonical B index; never for live placement.
		for cell in free:approved[cell]=true
		var surfaces:Array=[]
		for i in range(mini(8,free.size())):surfaces.append({"confirmed":true,"visible":true,"cell":free[i]})
		var props:Array=[]
		var visible:Array=[]
		var biome:String=Scenic.ZONES[projection.layout.zoneId]
		for site in projection.sitePlacements:
			visible.append(site.siteId)
			var at:=Vector2i(site.x,site.y)
			var key:="art-v2/"+biome+"/ruin"
			if not Scenic.ART.has(key):continue
			for cell in free:
				if cell.distance_to(at)>8:continue
				var rect:=Scenic.footprint(cell,Scenic.ART[key],float(projection.tileSize),0)
				if reservations.query(index,rect).ok:
					props.append({"confirmed":true,"id":"qa/"+str(props.size()),"siteId":site.siteId,"siteVisible":true,"siteCell":at,"cell":cell,"assetId":key,"lod":1,"quarterTurn":0})
					break
			if props.size()>=4:break
		var result:=Pilot.plan(projection,visible,approved,props,surfaces,func(rect):return reservations.query(index,rect))
		if result.is_empty():view.free();failures+=1;continue
		var art:=Pilot.build(result)
		if art==null:view.free();failures+=1;continue
		view.add_child(art)
		await process_frame
		if not art.find_children("*","CollisionObject3D",true,false).is_empty() or view.projection_snapshot()!=projection:failures+=1
		print(JSON.stringify({"act":act,"plannedProps":result.props.size(),"plannedSurfaces":result.surfaces.size(),"batchNodes":art.get_child_count(),"runtimeEnabled":false}))
		view.free()
		await process_frame
	quit(1 if failures else 0)
