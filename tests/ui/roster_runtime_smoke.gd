extends SceneTree
const Roster=preload("res://scripts/character/character_roster.gd")
const Store=preload("res://scripts/character/profile_store.gd")
const Title=preload("res://scenes/start_menu.tscn")
var n:=0
var fail:=0
func check(ok:bool,label:String)->void:
	n+=1
	if not ok: fail+=1;push_error("FAIL "+label)
	else: print("PASS "+label)
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in 4:await process_frame
func run()->void:
	var path:=Store.new().directory
	if not OS.get_environment("XDG_DATA_HOME").get_file().begins_with("edran-roster-") or DirAccess.dir_exists_absolute(path):quit(2);return
	var ids:Array=[]
	for i in 12:
		var id:=Roster.create(path,"guerrero","Heroe %02d"%i,0)
		check(not id.is_empty() and id not in ids,"unique slot "+str(i))
		if id.is_empty():quit(1);return
		ids.append(id)
	check(Roster.inspect(path,true,true).size()==12 and Roster.create(path,"guerrero","Exceso",0)=="","max 12 same class")
	var old:=Roster.directory(path,ids[0])
	var bytes:=FileAccess.get_file_as_bytes(old.path_join("profile_0.json"))
	var title=Title.instantiate()
	root.add_child(title);current_scene=title
	await settle()
	var router=current_scene.get_node("TitleRouter")
	router._show("select")
	router.view.action_requested.emit({"kind":"select_character","characterId":ids[0],"revision":router.revision})
	check(router.view.review_deletion() and router.view.confirm_deletion(),"actual delete confirmation")
	await settle()
	check(Roster.archived(old) and FileAccess.get_file_as_bytes(old.path_join("profile_0.json"))==bytes and Roster.inspect(path,true,true).size()==11,"archive immutable old checkpoint")
	var extra:=Roster.create(path,"guerrero","Replacement",1)
	check(Roster.valid_id(extra) and extra not in ids and Roster.inspect(path,true,true).size()==12,"new slot after deletion")
	router._scan()
	router.selected=extra
	router._show("select")
	router.view.request_action("enter_character")
	await settle()
	var arena=current_scene
	check(arena.get("character_id")==extra and arena.get("display_name")=="Replacement","opaque slot launched")
	if arena.get("character_id")!=extra:quit(1);return
	arena.player.progression.grant("test-xp",500)
	arena.waypoint_zones.append("f0")
	check(arena.save_character(),"opaque slot saves")
	var a:=Store.new()
	a.directory=Roster.directory(path,extra)
	var b:=Store.new()
	b.directory=Roster.directory(path,ids[1])
	check(a.candidates()[0].profile.characterId==extra and int(a.candidates()[0].profile.progression.totalXp)==500 and int(b.candidates()[0].profile.progression.totalXp)==0 and a.candidates()[0].profile.waypointZones==["f0"] and not b.candidates()[0].profile.has("waypointZones"),"XP and waypoints isolated in same class slots")
	arena._toggle_menu(arena.pause_menu)
	check(arena._return_title(),"return title")
	await settle()
	router=current_scene.get_node("TitleRouter")
	check(router.selected==extra,"continue selection preserved")
	print("ROSTER_RUNTIME: ",n-fail,"/",n)
	quit(int(fail>0))
