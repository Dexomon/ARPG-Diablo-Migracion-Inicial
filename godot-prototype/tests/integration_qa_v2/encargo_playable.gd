extends SceneTree
## Runtime QA for A. Never use the active roster.
const Look = preload("res://scripts/character/appearance.gd")
const Doll = preload("res://scripts/character/hero_doll.gd")
const Roster = preload("res://scripts/character/character_roster.gd")
const Editor = preload("res://scripts/character_lobby/appearance_editor.gd")
const Stage = preload("res://scripts/character_lobby/lobby_stage.gd")
const Affinities = preload("res://scripts/integration_c/encargo_affinities.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		push_error(label)

func _clips(base: Doll, actor: Doll, same: bool, tag: String) -> void:
	var bank := base.animator.get_animation_list()
	_check(bank.size()==17 and actor.animator.get_animation_list()==bank,tag+" clips")
	for clip in bank:
		var a := base.animator.get_animation(clip)
		var b := actor.animator.get_animation(clip)
		if b==null: continue
		_check(a!=b and a.length==b.length and a.loop_mode==b.loop_mode,tag+" timing")
		var changed := false
		for track in a.get_track_count():
			var path := a.track_get_path(track)
			var count := a.track_get_key_count(track)
			_check(path==b.track_get_path(track) and count==b.track_get_key_count(track),tag+" path")
			var joint := String(path.get_name(path.get_name_count()-1))
			for i in count:
				_check(a.track_get_key_time(track,i)==b.track_get_key_time(track,i),tag+" time")
				if a.track_get_key_value(track,i)!=b.track_get_key_value(track,i):
					changed = true
					_check(not same and joint in ["head","armR","armL","torso"],tag+" changed "+joint)
		_check(changed==((not same) and clip!="defeat"),tag+" variation "+clip)
		var extra := 0 if same or clip!="defeat" else 3
		if actor.has_node("HeroRig/Tail"): extra += 1
		_check(b.get_track_count()==a.get_track_count()+extra,tag+" additional tracks")
		for track in range(a.get_track_count(),b.get_track_count()):
			_check(actor.has_node(b.track_get_path(track)),tag+" attachment")

func _run() -> void:
	for cls in Look.STYLES:
		var human := Doll.new()
		root.add_child(human)
		human.build(Look.defaults(cls))
		_check(Look.valid(cls,{}) and Look.lineage({})=="human",cls+" legacy")
		for key in Look.Lineages.LOOKS:
			var tag: String = cls+"/"+key
			var look := Look.for_lineage(cls,key)
			var restored := Look.normalized(cls,JSON.parse_string(JSON.stringify(look)))
			_check(restored==look and Look.lineage(restored)==key,tag+" JSON")
			if restored.is_empty(): continue
			var actor := Doll.new()
			root.add_child(actor)
			actor.build(restored)
			_clips(human,actor,key=="human",tag)
			var hand := actor.find_child("handR",true,false)
			var face: Mesh = actor._pieces.face[0].mesh
			actor.wear(Look.PREVIEW)
			actor.wear([])
			_check(hand!=null and actor.find_child("handR",true,false)==hand,tag+" grip")
			_check(face!=null and actor._pieces.face[0].mesh==face,tag+" head")
			_check(actor._pieces.haircut[0].visible==(key=="human"),tag+" human hair")
			if key!="human":
				restored.face = 1
				restored.haircut = 2
				actor.update_look(restored,[])
				_check(actor._form._earrings[0].visible,tag+" ears")
				if key in ["vaelun","durgan"]:
					_check(actor._pieces.face[0].mesh!=face,tag+" alternative")
			actor.free()
		human.free()
	var sample := Look.for_lineage("guerrero","tharun")
	for patch in [{"lineage":"human"},{"lineage":"??"},{"lineage":1},{"version":Look.VERSION},
			{"cls":"monje"},{"face":2},{"haircut":3},{"bonus":1}]:
		_check(not Look.valid("guerrero",sample.merged(patch,true)),"bad lineage "+str(patch))
	var source := {"life":100,"speed":100,"restore":100}
	_check(Affinities.changes("human").is_empty() and Affinities.preview("human",source)==source,"neutral")
	var neutral := Affinities.preview("human",source)
	_check(typeof(neutral.life)==TYPE_INT,"neutral preserves the numeric type")
	neutral.life = 0
	_check(source.life==100 and Affinities.preview("human",{"life":INF}).is_empty() and Affinities.preview("human",{"unknown":1}).is_empty(),"neutral validation and copy")
	var after := Affinities.preview("tharun",source)
	_check(after=={"life":103.0,"speed":98.0,"restore":100.0} and source.life==100,"sandbox")
	_check(Affinities.preview("orvel",{"life":INF}).is_empty(),"infinite")
	_check(Affinities.preview("???",source).is_empty(),"unknown")
	_editor_and_stage()
	_profiles(sample)
	print("Lineage failures: ",failures)
	quit(1 if failures>0 else 0)

func _editor_and_stage() -> void:
	var editor := Editor.new()
	root.add_child(editor)
	editor.select_class("guerrero")
	var keys := Look.Lineages.LOOKS.keys()
	editor._choose_lineage(keys.find("vaelun"))
	editor._shape(1,"face")
	editor._choose_lineage(keys.find("human"))
	_check(editor.value()==Look.defaults("guerrero"),"restore original")
	editor._choose_lineage(keys.find("vaelun"))
	_check(editor.value().face==1,"restore antler choice")
	var stage := Stage.new()
	root.add_child(stage)
	var row := {"classId":"guerrero","id":"test","status":"preview","appearance":editor.value()}
	stage.set_roster([row],"test",false,true)
	for clip in Editor.GESTURES:
		_check(stage.preview_gesture(clip),"preview "+clip)
	stage.set_roster([row],"test",true,true)
	_check(not stage.preview_gesture("slip"),"reduced motion")
	row.appearance = Look.defaults("guerrero")
	stage.set_roster([row],"test",false,true)
	_check(not stage.preview_gesture("slip"),"no overrides on human")
	stage.free()
	editor.free()

func _profiles(sample: Dictionary) -> void:
	var tmp := "user://lineage-"+Crypto.new().generate_random_bytes(12).hex_encode()
	for look in [sample,Look.defaults("guerrero"),{}]:
		var id := Roster.create(tmp,"guerrero","Prueba",0,look)
		var row: Dictionary = Roster.inspect(tmp,true,true).get(id,{})
		_check(not id.is_empty() and row.get("appearance")==look and row.get("status")=="saved","roster")
		if id.is_empty(): continue
		var path := Roster.directory(tmp,id)
		for slot in 2:
			var journal := path.path_join("profile_%d.json"%slot)
			if FileAccess.file_exists(journal): DirAccess.remove_absolute(ProjectSettings.globalize_path(journal))
		if path!=tmp: DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp.path_join("roster")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
