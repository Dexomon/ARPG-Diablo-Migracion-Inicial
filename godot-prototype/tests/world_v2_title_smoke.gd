extends SceneTree
const Router=preload("res://scripts/ui/title_router.gd")
const Keys=["edran/session_character_id","edran/session_class","edran/last_title_session","edran/temporary_character"]
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
	else: print("PASS: "+msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var before:Dictionary={}
	for key in Keys:before[key]=ProjectSettings.get_setting(key,null)
	var path:="user://world-v2-title-"+Crypto.new().generate_random_bytes(8).hex_encode()
	var title:=Router.new()
	title.profile_root=path
	title.settings_path=path.path_join("prefs.cfg")
	root.add_child(title)
	current_scene=title
	await process_frame
	check(not title.view.buttons.expedition.visible and title.view.buttons.expedition.disabled,"expedition hidden in cover")
	title._request({"kind":"expedition","revision":title.revision})
	check(current_scene==title and not title._launching,"forged expedition action blocked")
	title._request({"kind":"options","revision":title.revision})
	await process_frame
	var opts=title.view
	check(title.page=="options" and not opts._cap("worldV2") and opts.world_v2.get_parent()==null and opts.maps.get_parent()==null,"no legacy World V2 or admin-map scene entry")
	opts._ask("world_v2")
	check(opts.operation.is_empty(),"disabled option cannot confirm")
	for kind in ["world_v2","admin_maps"]:
		title._request({"kind":kind,"revision":title.revision})
		check(current_scene==title and not title._launching,"forged "+kind+" blocked")
	check(not title._launch_world_v2(Router.EXPEDITION_SCENE) and not title._launch_world_v2("res://scenes/admin_exploration.tscn"),"router refuses direct calls")
	var same:=true
	for key in Keys:
		if before[key]!=ProjectSettings.get_setting(key,null):same=false
	check(same and not DirAccess.dir_exists_absolute(path),"no character session or profile writes")
	title._request({"kind":"admin","revision":title.revision})
	check(title.page=="select" and current_scene==title,"no character: Admin directs to normal character selection")
	print("WORLD_V2_DISABLED: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
