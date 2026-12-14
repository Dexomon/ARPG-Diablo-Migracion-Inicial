extends SceneTree
const Expedition=preload("res://tools/world_v2/expedition.gd")
const Dialogue=preload("res://scripts/expeditions_c/hub_dialogue.gd")
const NPC=preload("res://scripts/world_npc_core/catalog.gd")
var checks:=0
var failures:=0
func check(ok: bool, name: String) -> void:
	checks+=1
	if not ok:
		failures+=1
		printerr(name)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var game=load("res://tools/world_v2/expedition.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game._embark(0,"hub/act-0")
	check(game._started,"started")
	if not game._started:
		quit(1)
		return
	var directory=game._trail.directory
	var before=game._rewards.inspection()
	for id in directory.posts:
		var post: Dictionary=directory.posts[id]
		game._actor.global_position=game._view.tile_center(directory.destinations[id].cell)
		var data: Dictionary=game._near_dialogue()
		if post.get("npcId","").is_empty():
			check(data.is_empty(),"local fixture not NPC: "+id)
			continue
		check(data.get("npcId")==post.npcId and data.get("lines",[]).size()==2,"canonical lines "+id)
		if data.is_empty():
			continue
		game._pause()
		game._command("talk")
		check(game._menu._title.text==data.speaker,"real dialogue menu "+id)
		game._command("pause")
		game._command("close")
	check(Dialogue.project(directory,game._view,Vector3(99999,0,99999)).is_empty(),"remote interaction denied")
	check(game._rewards.inspection()==before,"no economic mutation")
	game.queue_free()
	await process_frame
	print("HUB_DIALOGUE: ",checks-failures,"/",checks)
	quit(0 if failures==0 else 1)
