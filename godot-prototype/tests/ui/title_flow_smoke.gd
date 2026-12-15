extends SceneTree
## Real title→create→checkpoint→refuge→save→return→continue, with no user saves.
const Store=preload("res://scripts/character/profile_store.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
const Factory=preload("res://scripts/character/profile_factory.gd")
const Settings=preload("res://scripts/ui/menu_settings.gd")
const Profile=preload("res://scripts/character/character_profile.gd")
const Look=preload("res://scripts/character/appearance.gd")
const Title=preload("res://scenes/start_menu.tscn")
var checks:=0
var fail:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if ok: print("PASS: "+label)
	else: fail+=1; push_error("FAIL: "+label)
func _initialize()->void: call_deferred("run")
func settle()->void:
	for i in 4: await process_frame
func send(router,kind:String,extra:Dictionary={})->void:
	router.view.action_requested.emit(extra.merged({"kind":kind,"revision":router.revision}))
func current_router()->Node:
	return current_scene.get_node_or_null("TitleRouter")
func run()->void:
	var root_path:=Store.new().directory
	if OS.get_name()!="Linux" or not OS.get_environment("XDG_DATA_HOME").get_file().begins_with("edran-title-flow-") or "--isolated-title-flow" not in OS.get_cmdline_user_args() or DirAccess.dir_exists_absolute(root_path):
		push_error("Requires fresh isolated XDG_DATA_HOME and --isolated-title-flow")
		quit(2); return
	var title=Title.instantiate()
	root.add_child(title)
	current_scene=title
	await settle()
	var router=current_router()
	if not is_instance_valid(router): push_error("Missing title router"); quit(1); return
	check(router.page=="cover" and router.view.model.status=="empty" and router.view.buttons.continue.disabled,"new real title shows empty, continue disabled")
	check(router._music.stream!=null,"original music imported in title")
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size=dims
		await settle()
		for kind in router.view.buttons:
			check(root.get_visible_rect().encloses(router.view.buttons[kind].get_global_rect()),"title button %s inside %s"%[kind,dims])
	router.view.buttons.options.pressed.emit()
	await settle()
	check(router.page=="options","options via actual cover button")
	send(router,"apply_options",{"values":{"master":42,"fullscreen":false}})
	check(Settings.read().volume==42 and is_equal_approx(AudioServer.get_bus_volume_db(0),linear_to_db(.42)),"real option persisted and applied")
	send(router,"apply_options",{"values":{"master":101,"fullscreen":false}})
	check(Settings.read().volume==42 and router.view.model.status=="error","invalid option rejected without mutation")
	send(router,"back")
	check(router.page=="cover","back from settings")
	router.view.buttons.characters.pressed.emit()
	await settle()
	check(router.page=="select" and router.view.inspection().model.characters.is_empty() and not router.view.inspection().createDisabled,"empty real lobby")
	var stale:int=router.revision
	check(router.view.request_action("open_create"),"create view emits request")
	await settle()
	check(router.page=="create" and router.view.inspection().creation.classes.size()==7,"real seven class creation")
	router.view.action_requested.emit({"kind":"back","revision":stale})
	check(router.page=="create","stale navigation rejected")
	var creation=router.view._creation
	if creation.selected_class()!="paladín": check(creation.choose_class("paladín"),"choose actual class")
	check(creation.set_draft_name("Aurel") and creation.choose_difficulty(2),"name and difficulty draft")
	creation._customize.button_pressed=true
	creation._toggle_customization()
	creation._editor._select_channel("cloth")
	creation._editor._color(Color("#3768c5"))
	var expected_look:Dictionary=creation.look().duplicate(true)
	check(expected_look.get("colors",{}).get("cloth")=="3768c5","real campaign appearance editor changes cloth tint")
	check(router.view.review_creation(),"creation confirmation visible")
	check(not DirAccess.dir_exists_absolute(root_path),"review does not write files")
	check(router.view.confirm_creation(),"confirmation requests real creation")
	await settle()
	check(router.page=="select" and router.view.inspection().model.selectedId=="paladín","created saved character selected in lobby")
	var store=Store.new()
	store.directory=Classes.profile_directory(root_path,"paladín")
	var candidates:Array=store.candidates()
	check(candidates.size()==1 and candidates[0].profile.displayName=="Aurel" and int(candidates[0].profile.difficulty)==2,"actual checksummed saved name/difficulty")
	check(candidates.size()==1 and Look.normalized("paladín",candidates[0].profile.get("appearance",{}))==expected_look,"custom appearance in checksummed campaign profile")
	var first:PackedByteArray=FileAccess.get_file_as_bytes(store.directory.path_join("profile_0.json"))
	check(not Factory.create(root_path,"paladín","Other",0) and first==FileAccess.get_file_as_bytes(store.directory.path_join("profile_0.json")),"no overwrite even directly via factory")
	check(router.view.request_action("open_create"),"open second creation")
	check(router.view.inspection().model.capabilities.creatableClassIds.has("paladín"),"same class is creatable in another slot")
	send(router,"create_character",{"name":"Aurel","classId":"guerrero","difficultyIndex":0,"appearance":{}})
	check(router.page=="create" and not DirAccess.dir_exists_absolute(root_path.path_join("class-guerrero")) and not Store.new().has_files(),"duplicate name rejected")
	send(router,"back")
	check(router.view.request_action("enter_character"),"enter selected through actual lobby")
	await settle()
	var arena=current_scene
	check(arena.scene_file_path.ends_with("refuge_start.tscn") and arena.selected_class=="paladín" and arena.display_name=="Aurel" and arena.difficulty==2 and arena.in_refuge and arena.calibrated,"load real character in refuge")
	if not arena.scene_file_path.ends_with("refuge_start.tscn"): quit(1);return
	check(is_instance_valid(arena.hud.shared_combat_bar) and arena.hud.shared_combat_bar.combat_only and not arena.hud._legacy_action.visible,"campaign uses expedition combat bar")
	check(arena.player.visual.model.has_node("HeroRig"),"custom modular hero active in real campaign")
	check(arena.player.appearance==expected_look,"actual campaign player uses the chosen appearance")
	var life:Node=arena.refuge_view.get_node_or_null("StreetLife")
	check(is_instance_valid(life) and life.get_child_count()==9,"nine walking residents instantiated in actual campaign refuge")
	check(arena.inventory.equipment().has("arma") if arena.inventory.has_method("equipment") else not arena.inventory.export_state().is_empty(),"starter inventory restored")
	arena.player.progression.grant("title-flow-xp",500)
	var xp:int=arena.player.progression.snapshot().totalXp
	arena._toggle_menu(arena.pause_menu)
	check(paused and arena.audiovisual.ui.inspection().accepted>=1 and arena.audiovisual.sfx.inspection().maxVoices==13,"real pause with UI sound and reserved voices")
	check(arena.save_character(),"actual save")
	check(store.candidates()[0].profile.displayName=="Aurel","saved name preserved")
	check(Look.normalized("paladín",store.candidates()[0].profile.get("appearance",{}))==expected_look,"campaign save preserves selected appearance")
	check(arena._return_title(),"return to title")
	await settle()
	router=current_router()
	check(is_instance_valid(router) and router.view.model.lastCharacter.name=="Aurel" and not paused,"continue summary uses actual saved name")
	router.view.buttons.continue.pressed.emit()
	await settle()
	arena=current_scene
	check(arena.selected_class=="paladín" and arena.player.progression.snapshot().totalXp==xp and arena.display_name=="Aurel","continue restores exact XP and name")
	check(arena.player.appearance==expected_look and arena.player.visual.model.has_node("HeroRig"),"continue restores chosen appearance and modular model")
	arena._toggle_menu(arena.pause_menu)
	check(arena._return_title(),"return from saved character")
	await settle()
	router=current_router()
	var before:Array=store.candidates()
	router.view.buttons.options.pressed.emit()
	send(router,"admin")
	await settle()
	arena=current_scene
	check(arena.admin_training and not arena._save_allowed and not arena.save_character(),"admin launches disposable training")
	check(store.candidates()==before,"training cannot write checkpoint")
	arena._toggle_menu(arena.pause_menu)
	check(arena._return_title(),"training return to title")
	await settle()
	router=current_router()
	router.view.buttons.characters.pressed.emit()
	await settle()
	check(router.view.inspection().model.characters.size()==1 and router.view.inspection().model.characters[0].name=="Aurel","lobby shows only saved character")
	# Corrupt new class and prove no replacement; corrupted profile is shown blocked.
	var invalid=Store.new()
	invalid.directory=Classes.profile_directory(root_path,"cazador")
	DirAccess.make_dir_recursive_absolute(invalid.directory)
	var bad=FileAccess.open(invalid.directory.path_join("profile_0.json"),FileAccess.WRITE)
	bad.store_string("corrupt")
	bad.close()
	router._scan()
	router._show("select")
	check(router.summaries.cazador.status=="blocked" and router.view.inspection().model.capabilities.creatableClassIds.has("cazador"),"corrupt slot protected; new slot available")
	check(not Factory.create(root_path,"cazador","New",0) and FileAccess.get_file_as_string(invalid.directory.path_join("profile_0.json"))=="corrupt","factory refuses corrupt class overwrite")
	check(not Profile.valid_display_name(" Bad ") and not Profile.valid_display_name("line\nbreak") and Profile.valid_display_name("Éowen"),"name boundary")
	print("TITLE_FLOW: ",checks-fail,"/",checks)
	quit(1 if fail else 0)
