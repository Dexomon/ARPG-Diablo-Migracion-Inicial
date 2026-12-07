extends SceneTree
## Real factory on all seven classes, separate temporary directories.
const Factory=preload("res://scripts/character/profile_factory.gd")
const Summary=preload("res://scripts/ui/profile_summary.gd")
const Classes=preload("res://scripts/character/class_catalog.gd")
const Store=preload("res://scripts/character/profile_store.gd")
const Profile=preload("res://scripts/character/character_profile.gd")
var checks:=0
var fail:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:fail+=1;push_error(label)
func _initialize()->void:call_deferred("run")
func run()->void:
	if OS.get_name()!="Linux" or not OS.get_environment("XDG_DATA_HOME").get_file().begins_with("edran-factory-") or not "--isolated-factory" in OS.get_cmdline_user_args():
		quit(2);return
	var folder:String="user://factory-"+Crypto.new().generate_random_bytes(8).hex_encode()
	var snapshots:Dictionary={}
	var names:Array=[]
	for i in Classes.IDS.size():
		var cls:String=Classes.IDS[i]
		var name:String="Viajero%d"%i
		names.append(name)
		var difficulty:int=i%4
		check(Factory.create(folder,cls,name,difficulty),"create "+cls)
		var store=Store.new()
		store.directory=Classes.profile_directory(folder,cls)
		var rows:Array=store.candidates()
		check(rows.size()==1 and rows[0].profile.cls==cls and rows[0].profile.displayName==name and int(rows[0].profile.difficulty)==difficulty,"real initial profile "+cls)
		if rows.size()!=1:quit(1);return
		var path:String=store.directory.path_join("profile_0.json")
		snapshots[path]=FileAccess.get_file_as_bytes(path)
		check(not Factory.create(folder,cls,"Replacement",0),"no overwrite "+cls)
		check(FileAccess.get_file_as_bytes(path)==snapshots[path],"unchanged bytes "+cls)
	var m:=Summary.inspect(folder,true,true)
	for i in Classes.IDS.size():
		var row:Dictionary=m[Classes.IDS[i]]
		check(row.status=="saved" and row.level==1 and row.paragon==0 and row.name==names[i] and row.difficulty==i%4,"real summary "+Classes.IDS[i])
	for p in snapshots:
		check(FileAccess.get_file_as_bytes(p)==snapshots[p],"all independent "+str(p))
	check(not Factory.create(folder,"fake","Invalid",0),"unknown class")
	check(not Factory.create("user://not-created","guerrero","\n",0),"invalid name")
	check(not Factory.create("user://not-created","guerrero","Valid",4),"invalid difficulty")
	check(not DirAccess.dir_exists_absolute("user://not-created"),"invalid inputs don't write")
	print("PROFILE_FACTORY: ",checks-fail,"/",checks)
	quit(1 if fail else 0)
