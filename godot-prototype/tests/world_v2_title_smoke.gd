extends SceneTree
const Router=preload("res://scripts/ui/title_router.gd")
const Keys=["edran/session_character_id","edran/session_class","edran/last_title_session","edran/temporary_character"]
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error(msg)
func _initialize()->void:call_deferred("_run")
func _run()->void:
	var before:Dictionary={}
	for key in Keys:before[key]=ProjectSettings.get_setting(key,null)
	var suffix:=Crypto.new().generate_random_bytes(8).hex_encode()
	var path:="user://world-v2-title-"+suffix
	var title:=Router.new()
	title.profile_root=path
	title.settings_path=path.path_join("prefs.cfg")
	root.add_child(title)
	current_scene=title
	title._request({"kind":"options","revision":title.revision})
	await process_frame
	var opts=title.view
	check(title.page=="options" and opts._cap("worldV2") and opts.world_v2.get_parent()!=null,"available World V2 option")
	opts.world_v2.pressed.emit()
	check(opts.operation=="world_v2" and current_scene==title,"explicit confirmation")
	opts.cancel.pressed.emit()
	check(opts.operation.is_empty() and current_scene==title,"cancel keeps title")
	opts.world_v2.pressed.emit()
	opts.confirm.pressed.emit()
	await process_frame
	await process_frame
	await process_frame
	var sandbox=current_scene
	check(is_instance_valid(sandbox) and sandbox.scene_file_path.ends_with("combat_preview.tscn"),"confirmed navigation")
	if is_instance_valid(sandbox) and sandbox.scene_file_path.ends_with("combat_preview.tscn"):
		check(is_instance_valid(sandbox._population) and sandbox._population.inspection().balanced,"real pilot started")
		var same:=true
		for key in Keys:
			if before[key]!=ProjectSettings.get_setting(key,null):same=false
		check(same and not DirAccess.dir_exists_absolute(path),"no character session or profile writes")
		sandbox._return_to_title()
		await process_frame
		await process_frame
		await process_frame
		check(is_instance_valid(current_scene) and current_scene.scene_file_path.ends_with("start_menu.tscn"),"return to same title project")
	print("WORLD_V2_TITLE: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
