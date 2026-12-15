extends SceneTree
## Run in an imported build. Profiles use a unique disposable directory.
const Look = preload("res://scripts/character/appearance.gd")
const Doll = preload("res://scripts/character/hero_doll.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const Roster = preload("res://scripts/character/character_roster.gd")
const Creation = preload("res://scripts/character_lobby/creation_panel.gd")
const Fixtures = preload("res://tests/character_lobby/fixtures.gd")
var failures := 0

func _initialize() -> void:
	_run.call_deferred()

func _check(ok: bool, context: String) -> void:
	if ok: return
	failures += 1
	push_error(context)

func _run() -> void:
	for cls in Classes.IDS:
		var look := Look.defaults(cls)
		_check(Look.valid(cls,{}) and Look.valid(cls,look),cls+" defaults")
		_check(Look.normalized(cls,JSON.parse_string(JSON.stringify(look)))==look,cls+" JSON")
		var actor := Doll.new()
		root.add_child(actor)
		actor.build(look)
		_check(not actor.is_processing(),cls+" no NPC updates")
		for clip in ["edran_c/idle","edran_c/walk","edran_c/run","edran_c/slip","defeat"]:
			_check(actor.animator.has_animation(clip),cls+" "+clip)
		var hand := actor.find_child("handR",true,false)
		var initial := Look.outfit(look,[])
		for mask in (1<<Look.PREVIEW.size()):
			var worn := []
			for i in Look.PREVIEW.size():
				if mask & (1<<i): worn.append(Look.PREVIEW[i])
			actor.wear(worn)
			var outfit := Look.outfit(look,worn)
			_check((outfit.top in [2,5])==worn.has("pecho"),cls+" chest")
			_check((outfit.wrist==2)==worn.has("guantes"),cls+" gloves")
			_check((outfit.calf!=0)==worn.has("botas"),cls+" boots")
			_check(actor._ring.visible==worn.has("anillo"),cls+" signet")
			for key in outfit:
				for mesh in actor._pieces[key]:
					_check(mesh.mesh==Doll._parts[key+str(outfit[key])],cls+" "+key)
		look.helmet = false
		actor.update_look(look,Look.PREVIEW)
		_check(Look.outfit(look,Look.PREVIEW).haircut==initial.haircut,cls+" hide helmet")
		actor.wear([])
		_check(hand!=null and actor.find_child("handR",true,false)==hand,cls+" stable anchor")
		_check(Look.outfit(actor._look,actor._worn)==initial,cls+" revert")
		actor.free()
	var good := Look.defaults("guerrero")
	for bad in [null,[],{"path":"res://untrusted"},good.merged({"face":1.2},true),good.merged({"build":99},true),good.merged({"cls":"monje"},true),good.merged({"helmet":1},true),good.merged({"extra":0}),good.merged({"version":"future"},true)]:
		_check(not Look.valid("guerrero",bad),"invalid appearance")
	for invalid in ["#123456","bad","123456ff","xxxxxx",null]:
		var bad := good.duplicate(true)
		bad.colors.cloth = invalid
		_check(not Look.valid("guerrero",bad),"invalid tint")
	var panel := Creation.new()
	root.add_child(panel)
	panel.configure(Fixtures.creation(1,0,-1),true)
	panel.choose_class("guerrero")
	panel._customize.button_pressed = true
	panel._toggle_customization()
	panel._editor._select_channel("boots")
	panel._editor._color(Color("#3768c5"))
	_check(panel.preview_slots().has("botas"),"gear preview")
	panel.choose_class("monje")
	_check(panel.look()==Look.defaults("monje"),"independent draft")
	panel.choose_class("guerrero")
	_check(panel.look().colors.boots=="3768c5","recover draft")
	_check(panel.set_draft_name("Prueba") and panel.start_review(),"review")
	var snapshot := panel.review_request()
	_check(snapshot.get("appearance")==panel.look() and panel.preview_slots().is_empty(),"appearance only")
	panel.free()
	_profiles(good)
	print("Hero wardrobe failures: ",failures)
	quit(1 if failures>0 else 0)

func _profiles(first: Dictionary) -> void:
	var tmp := "user://wardrobe-"+Crypto.new().generate_random_bytes(12).hex_encode()
	var second := first.duplicate(true)
	second.colors.armor = "224488"
	var a := Roster.create(tmp,"guerrero","Uno",0,first)
	var b := Roster.create(tmp,"guerrero","Dos",0,second)
	var c := Roster.create(tmp,"monje","Anterior",0)
	var rows := Roster.inspect(tmp,true,true)
	_check(rows.size()==3 and a!=b,"three profiles")
	for pair in [[a,first],[b,second],[c,{}]]:
		var row: Dictionary = rows.get(pair[0],{})
		_check(row.get("appearance")==pair[1] and row.get("status")=="saved","read back "+pair[0])
		_check(row.get("worn")==["arma"],"preview never supplies items")
		if pair[0].is_empty(): continue
		var path := Roster.directory(tmp,pair[0])
		for slot in 2:
			var journal := path.path_join("profile_%d.json"%slot)
			if FileAccess.file_exists(journal): DirAccess.remove_absolute(ProjectSettings.globalize_path(journal))
		if path!=tmp: DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp.path_join("roster")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(tmp))
