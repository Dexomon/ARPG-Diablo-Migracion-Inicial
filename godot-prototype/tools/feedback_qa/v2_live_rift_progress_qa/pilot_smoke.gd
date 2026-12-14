extends SceneTree
const Q=preload("res://scripts/presentation_v2/v2_live_rift_progress_qa/qa.gd")
func _initialize()->void:call_deferred("_run")
func _select(scene,id:String)->bool:
	for i in range(scene._regions.size()):
		if scene._regions[i].id==id:
			scene._choice.select(i);scene._load_region()
			return is_instance_valid(scene._journey) and scene._journey.current()==id
	return false
func _run()->void:
	var source=load("res://tools/world_v2/combat_preview.tscn")
	if not source is PackedScene:quit(2);return
	var scene=source.instantiate();root.add_child(scene)
	await process_frame
	var failed:=0
	for extreme in [false,true]:
		scene._level70.button_pressed=extreme
		if not _select(scene,"hub/act-4" if extreme else "hub/act-0"):failed+=1;continue
		var player=scene._actor
		var position:Vector3=player.global_position
		var before:int=scene._rift_stones
		if not scene._start_rift(extreme):failed+=1;continue
		var r=scene._dungeon
		var q:=Q.inspect(r.snapshot(),true,before,scene._rift_stones)
		if q.is_empty() or not q.matchesMode or not q.stoneMatchesEntry:failed+=1
		if extreme:r.advance(900.0)
		player.global_position=r.entrance()
		if not scene._return_dungeon() or scene._actor!=player or player.global_position!=position:failed+=1
		await process_frame
		if scene._rift_progress.visible:failed+=1
	scene.free()
	await process_frame
	quit(1 if failed else 0)
