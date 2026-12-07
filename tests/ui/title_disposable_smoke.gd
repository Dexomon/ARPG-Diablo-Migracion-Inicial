extends SceneTree
const Store=preload("res://scripts/character/profile_store.gd")
var checks:=0
var fail:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:fail+=1;push_error(label)
func _initialize()->void:call_deferred("run")
func run()->void:
	if "--no-save" not in OS.get_cmdline_user_args():quit(2);return
	var title=load("res://scenes/start_menu.tscn").instantiate()
	root.add_child(title)
	current_scene=title
	await process_frame
	var r=title.get_node("TitleRouter")
	r.view.buttons.characters.pressed.emit()
	check(r.view.request_action("open_create"),"disposable creation open")
	var c=r.view._creation
	check(c.set_draft_name("Temporal") and c.choose_difficulty(1),"disposable draft")
	check(r.view.review_creation() and r.view.confirm_creation(),"disposable confirm")
	for i in 4:await process_frame
	var arena=current_scene
	check(arena.scene_file_path.ends_with("refuge_start.tscn") and arena.display_name=="Temporal" and arena.difficulty==1 and not arena._save_allowed,"actual temporary session with name/difficulty")
	check(not arena.save_character() and not Store.new().has_files(),"disposable write refused")
	arena._toggle_menu(arena.pause_menu)
	check(arena._return_title(),"return without save")
	for i in 4:await process_frame
	r=current_scene.get_node("TitleRouter")
	check(r.view.model.status=="empty" and r.view.buttons.continue.disabled,"nothing persisted")
	print("TITLE_DISPOSABLE: ",checks-fail,"/",checks)
	quit(1 if fail else 0)
