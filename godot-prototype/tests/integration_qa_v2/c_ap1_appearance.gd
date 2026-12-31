extends SceneTree
const Look=preload("res://scripts/character/appearance.gd")
const Editor=preload("res://scripts/character_lobby/appearance_editor.gd")
const Roster=preload("res://scripts/character/character_roster.gd")
var failures:=0

func check(ok:bool,label:String)->void:
	if not ok:
		push_error(label)
		failures+=1

func _initialize()->void:
	run.call_deferred()

func run()->void:
	var editor:=Editor.new()
	root.add_child(editor)
	for cls in Look.STYLES:
		editor.select_class(cls)
		for key in Look.Lineages.LOOKS:
			var legacy:=Look.for_lineage(cls,key)
			var before:=legacy.duplicate(true)
			var wrong:=legacy.duplicate(true)
			wrong.sex="f"
			check(not Look.valid(cls,wrong),"strict v1/v2")
			for choice in ["f","m"]:
				var look:=Look.with_sex(legacy,choice)
				check(Look.normalized(cls,JSON.parse_string(JSON.stringify(look)))==look,"roundtrip")
				check(Look.sex(look)==choice and Look.lineage(look)==key and legacy==before,"isolation")
				for bad in ["",false,null,1,"F",{}]:
					var broken:=look.duplicate(true)
					broken.sex=bad
					check(not Look.valid(cls,broken),"bad sex")
			editor._choose_lineage(Look.Lineages.LOOKS.keys().find(key))
			for n in [1,0,1]:
				editor._choose_sex(n)
				check(editor.value()==Look.with_sex(legacy,["m","f"][n]),"switch "+cls+"/"+key)
	editor.free()
	var tmp:="user://ap1-"+Crypto.new().generate_random_bytes(12).hex_encode()
	var first:=Roster.create(tmp,"guerrero","Vega",0,Look.for_lineage("guerrero","vaelun"))
	var second:=Roster.create(tmp,"guerrero","Sol",1,Look.defaults("guerrero"))
	var snapshots:=Roster.inspect(tmp,true,true)
	if first.is_empty() or second.is_empty() or snapshots.size()!=2:
		check(false,"fixture")
	else:
		var row:Dictionary=snapshots[first]
		var edited:=Look.with_sex(row.appearance,"f")
		check(not Roster.edit_appearance(tmp,second,row,edited),"wrong id")
		check(not Roster.edit_appearance(tmp,first,row,Look.defaults("guerrero")),"lineage")
		check(Roster.edit_appearance(tmp,first,row,edited),"save")
		check(not Roster.edit_appearance(tmp,first,row,row.appearance),"stale")
		var after:=Roster.inspect(tmp,true,true)
		check(after[first].appearance==edited and snapshots[second]==after[second],"restore")
		var store:=Roster.Store.new()
		store.directory=Roster.directory(tmp,first)
		var slots:=store.candidates()
		if slots.size()==2:
			slots[0].profile.erase("appearance")
			slots[1].profile.erase("appearance")
			check(slots[0].profile==slots[1].profile,"only appearance")
		else: check(false,"rollback slot")
	quit(1 if failures else 0)
