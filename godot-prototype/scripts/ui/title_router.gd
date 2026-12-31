extends Control
const Look = preload("res://scripts/character/appearance.gd")
## Owns actual navigation, settings and creation. Views never write files.
const Arrival=preload("res://scripts/ui/obsidian/arrival.gd")
const CoopRoom=preload("res://scripts/coop/room.gd")
const CampaignLobby=preload("res://scripts/coop/lobby.gd")
var _room:CanvasLayer
const Cover=preload("res://scenes/front_menu/cover.tscn")
const Options=preload("res://scenes/front_menu/options.tscn")
const Lobby=preload("res://scenes/character_lobby/character_lobby.tscn")
const Classes=preload("res://scripts/character/class_catalog.gd")
const Presentation=preload("res://scripts/class_presentation/catalog.gd")
const Summary=preload("res://scripts/ui/profile_summary.gd")
const Settings=preload("res://scripts/ui/menu_settings.gd")
const Profile=preload("res://scripts/character/character_profile.gd")
const Roster=preload("res://scripts/character/character_roster.gd")
const Factory=preload("res://scripts/character/profile_factory.gd")
const Feedback=preload("res://scripts/ui_feedback_view/ui_feedback.gd")
const DIFFICULTIES=["Normal","Difícil","Experto","Maestro"]
const CLASS_SETTING="edran/session_class"
const PLAY_SCENE="res://scenes/refuge_start.tscn"
const ADMIN_SCENE="res://scenes/admin_training.tscn"
const ExpeditionAvailability=preload("res://scripts/integration/expedition_availability.gd")
const EXPEDITION_SCENE="res://tools/world_v2/expedition.tscn"
const WORLD_V2_SCENE="res://tools/world_v2/combat_preview.tscn"
var profile_root:String
var settings_path:String=Settings.PATH
var revision:int=0
var page:String="cover"
var selected:String=""
var settings:Dictionary={}
var summaries:Dictionary={}
var view:Control
var feedback
var _music:AudioStreamPlayer
var _sequence:int=0
var _busy:bool=false
var _launching:bool=false
var _saving:bool=false
var _core:bool=false

func _ready()->void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var args=OS.get_cmdline_user_args()
	_saving="--no-save" not in args
	_core=ProjectSettings.get_setting("edran/calibrated_combat",false) or "--calibrated" in args
	settings=Settings.read(settings_path)
	Settings.apply(settings)
	Settings.restore_display(get_tree(),settings_path,false)
	feedback=Feedback.new()
	feedback.simulate_playback=DisplayServer.get_name()=="headless"
	add_child(feedback)
	_music=AudioStreamPlayer.new()
	var stream=load("res://assets/edran_audio/music/exploration.ogg")
	if stream is AudioStreamOggVorbis:
		_music.stream=stream.duplicate()
		_music.stream.loop=true
		_music.volume_db=-19.0
	add_child(_music)
	if _music.stream!=null and DisplayServer.get_name()!="headless": _music.play()
	_scan()
	_show("cover")

func _process(_delta:float)->void:
	if is_instance_valid(feedback): feedback.advance(Time.get_ticks_msec())

func _sound(kind:String)->void:
	_sequence+=1
	feedback.consume({"id":"title:%d:%d"%[get_instance_id(),_sequence],"kind":kind,"nowMs":Time.get_ticks_msec()})

func _scan()->void:
	summaries=Roster.inspect(profile_root,_saving,_core)
	if selected.is_empty() or summaries.get(selected,{}).get("status")!="saved":
		selected=""
		var remembered:Variant=ProjectSettings.get_setting("edran/session_character_id","")
		if summaries.get(remembered,{}).get("status")=="saved" and ProjectSettings.get_setting("edran/last_title_session",false):
			selected=remembered
		else:
			var newest:int=-1
			for id in summaries:
				var row:Dictionary=summaries[id]
				if row.status=="saved" and int(row.get("modified",0))>newest:
					selected=id
					newest=int(row.modified)

func _rows()->Array:
	var rows:Array=[]
	for id in summaries:
		var row:Dictionary=summaries[id]
		rows.append({"id":id,"classId":row.classId,"name":row.name,"level":row.level,"paragon":row.paragon,"difficultyLabel":DIFFICULTIES[row.difficulty] if row.status=="saved" else "Guardado bloqueado","status":row.status,"appearance":row.get("appearance",{}),"worn":row.get("worn",[])})
	return rows

func _creatable()->Array:
	return Classes.IDS.duplicate() if _core and summaries.size()<Roster.MAX_CHARACTERS else []

func _classes()->Array:
	var rows:Array=[]
	for cls in Classes.IDS:
		var p=Presentation.describe(cls)
		p.description=Classes.definition(cls).description
		rows.append(p)
	return rows

func _model(message:String="")->Dictionary:
	if page in ["select","create"]:
		if message.is_empty() and not _saving: message="Modo temporal: no se guardará el personaje."
		var rows:=_rows()
		var creatable:=_creatable()
		return {"revision":revision,"mode":page,"characters":rows,"selectedId":selected if rows.any(func(r):return r.id==selected) else "","classes":_classes(),"status":"ready" if not rows.is_empty() else "empty","message":message,"capabilities":{"canCreate":not creatable.is_empty(),"creatableClassIds":creatable,"canEnter":rows.any(func(r):return r.status=="saved"),"multiplePerClass":true,"maxCharacters":Roster.MAX_CHARACTERS,"canDelete":_saving,"canEditAppearance":_saving and _core and not summaries.get(selected,{}).get("lookRevision","").is_empty(),"difficultyIndices":[0,1,2,3],"preview3d":DisplayServer.get_name()!="headless","reducedMotion":false}}
	var last:Dictionary={}
	for row in _rows():
		if row.id==selected and row.status=="saved":
			last={"id":row.id,"name":row.name,"classId":row.classId,"level":row.level,"difficultyLabel":row.difficultyLabel}
	var status:String="ready" if not last.is_empty() else ("blocked" if _rows().any(func(r):return r.status=="blocked") else "empty")
	var m={"revision":revision,"canContinue":not last.is_empty(),"lastCharacter":last,"options":{"master":settings.volume,"fullscreen":settings.fullscreen},"capabilities":{"master":true,"fullscreen":true,"admin":true,"worldV2":_world_v2_available()},"status":status}
	if page=="options":
		m.capabilities.graphics=true
		m.options.graphics=Settings.read_visual(settings_path)
	if page!="cover":
		m.page=page
		m.status="error" if not message.is_empty() else "ready"
		m.errorMessage=message
	return m

func _show(next:String,message:String="")->void:
	revision+=1
	var same:bool=is_instance_valid(view) and ((page in ["select","create"] and next in ["select","create"]) or (page in ["options","help","credits"] and next in ["options","help","credits"]) or page==next)
	page=next
	if same:
		view.refresh(_model(message))
		return
	if is_instance_valid(view):
		view.hide()
		remove_child(view)
		view.queue_free()
	var scene:PackedScene=Cover if page=="cover" else (Lobby if page in ["select","create"] else Options)
	view=scene.instantiate()
	view.action_requested.connect(_request)
	if page in ["select","create"]: view.bind_feedback(feedback)
	if not view.configure(_model(message)):
		push_error("Title view refused authority model")
	add_child(view)
	view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	if page=="cover": view.restore_focus()

func _launch(id:String,admin:bool=false)->bool:
	var cls:String=id if Classes.valid(id) else str(summaries.get(id,{}).get("classId",""))
	if _launching or not Classes.valid(cls): return false
	_launching=true
	ProjectSettings.set_setting(CLASS_SETTING,cls)
	ProjectSettings.set_setting("edran/session_character_id",id if not admin and _saving else "")
	if not admin: ProjectSettings.set_setting("edran/last_title_session",true)
	var arrival := Arrival.new()
	add_child(arrival)
	# La carga sincrónica debe empezar después de que se vea el panel.
	# En headless no hay imagen que presentar.
	if DisplayServer.get_name()=="headless":
		return _enter_scene(admin,arrival)
	RenderingServer.frame_post_draw.connect(_after_draw.bind(admin,arrival),CONNECT_ONE_SHOT)
	return true

func _after_draw(admin:bool,arrival:Control)->void:
	_enter_scene.call_deferred(admin,arrival)

func _enter_scene(admin:bool,arrival:Control)->bool:
	if not is_inside_tree(): return false
	if get_tree().change_scene_to_file(ADMIN_SCENE if admin else PLAY_SCENE)!=OK:
		arrival.queue_free()
		ProjectSettings.set_setting("edran/open_admin_on_entry",false)
		_launching=false
		_cancel_party()
		ProjectSettings.set_setting("edran/temporary_character",{})
		_show(page,"No se pudo iniciar la escena.")
		_sound("deny")
		return false
	return true

func _world_v2_available()->bool:
	return ExpeditionAvailability.ENABLED and _core and ResourceLoader.exists(WORLD_V2_SCENE) and ResourceLoader.exists("res://balance/encounter.gd") and ResourceLoader.exists("res://balance/character.gd")

func _launch_world_v2(scene:String=WORLD_V2_SCENE)->bool:
	if _launching or not _world_v2_available():return false
	# Do not write the character/session settings used by normal campaign launch.
	_launching=true
	if get_tree().change_scene_to_file(scene)!=OK:
		_launching=false
		_show(page,"No se pudo iniciar el piloto World V2.")
		_sound("deny")
		return false
	return true

func _request(req:Dictionary)->void:
	if is_instance_valid(_room) or _busy or _launching or not req.get("revision") is int or req.revision!=revision or not req.get("kind") is String: return
	_busy=true
	_handle(req)
	_busy=false

func _handle(req:Dictionary)->void:
	var kind:String=req.kind
	if page=="cover":
		match kind:
			"continue":
				var target:=selected
				_scan()
				if target==selected and summaries.get(target,{}).get("status")=="saved": _launch(target)
				else: _show("cover")
			"campaign_net":
				_scan()
				_sound("open")
				view.hide()
				var lobby:=CampaignLobby.new()
				_room=lobby
				lobby.rows=summaries
				lobby.selected=selected
				lobby.closed.connect(_close_coop)
				lobby.play.connect(_join_campaign)
				add_child(lobby)
			"coop":
				_sound("open")
				view.hide()
				_room=CoopRoom.new()
				_room.closed.connect(_close_coop)
				add_child(_room)
			"expedition": _launch_world_v2(EXPEDITION_SCENE)
			"characters": _scan(); _sound("open"); _show("select")
			"options","help","credits": _sound("open"); _show(kind)
			"quit": get_tree().quit()
		return
	if page in ["options","help","credits"]:
		if kind=="back": _sound("close"); _show("cover")
		elif page=="options" and kind=="admin_maps": _launch_world_v2("res://scenes/admin_exploration.tscn")
		elif page=="options" and kind=="admin":
			_scan()
			if summaries.get(selected,{}).get("status")=="saved":
				ProjectSettings.set_setting("edran/open_admin_on_entry",true)
				if not _launch(selected):
					ProjectSettings.set_setting("edran/open_admin_on_entry",false)
			else:
				_show("select","Elegí o creá un personaje. Admin está dentro de la partida normal (Esc).")
		elif page=="options" and kind=="world_v2": _launch_world_v2()
		elif page=="options" and kind=="apply_options":
			var v:Variant=req.get("values")
			if v is Dictionary and v.size()==(3 if v.has("graphics") else 2) and v.get("master") is int and v.master>=0 and v.master<=100 and v.get("fullscreen") is bool:
				var next={"volume":v.master,"fullscreen":v.fullscreen}
				var saved:=false
				if not v.has("graphics"):
					saved=Settings.write(next,settings_path)
				elif Settings.valid_visual(v.graphics):
					saved=Settings.write_visual(next,v.graphics,settings_path)
				if saved:
					settings=next
					Settings.apply(settings)
					if v.has("graphics"):Settings.apply_visual(get_tree(),v.graphics)
					_sound("confirm")
					_show(page)
					return
			_sound("deny")
			_show(page,"No se pudieron guardar las opciones.")
		return
	if page=="select":
		match kind:
			"back": _sound("close"); _scan(); _show("cover")
			"select_character":
				var id:Variant=req.get("characterId")
				if id is String and summaries.has(id) and summaries[id].status in ["saved","blocked"]:
					selected=id
					_show(page)
				else: _show(page,"El personaje ya no está disponible.")
			"enter_character":
				var id:Variant=req.get("characterId")
				_scan()
				if id is String and id==selected and summaries.get(id,{}).get("status")=="saved": _launch(id)
				else: _sound("deny"); _show(page,"No se pudo validar el personaje.")
			"edit_appearance":
				var draft:Variant=req.get("appearance")
				var saved:bool=_saving and _core and req.get("characterId")==selected and draft is Dictionary and Roster.edit_appearance(profile_root,selected,summaries.get(selected,{}),draft)
				_scan()
				_sound("confirm" if saved else "deny")
				_show(page,"Apariencia guardada." if saved else "No se pudo aplicar el cambio. Revisá el personaje y volvé a intentar.")
			"delete_character":
				var id:Variant=req.get("characterId")
				var name:Variant=req.get("name")
				if _saving and id is String and name is String and id==selected and Roster.archive(profile_root,id,name):
					selected=""; _scan(); _sound("confirm"); _show(page,"Personaje archivado.")
				else: _scan(); _sound("deny"); _show(page,"No se pudo archivar el personaje.")
			"open_create":
				_scan()
				if not _creatable().is_empty(): _sound("open"); _show("create")
				else: _show(page,"No hay clases disponibles para crear.")
		return
	if page=="create":
		if kind=="back": _sound("close"); _scan(); _show("select"); return
		if kind!="create_character": return
		_scan()
		var cls:Variant=req.get("classId")
		var character_name:Variant=req.get("name")
		var difficulty:Variant=req.get("difficultyIndex")
		if not Classes.valid(cls) or cls not in _creatable() or not Profile.valid_display_name(character_name) or not difficulty is int or difficulty not in [0,1,2,3] or not Look.valid(cls,req.get("appearance")):
			_sound("deny"); _show(page,"Clase, nombre, dificultad o apariencia no válidos."); return
		if _rows().any(func(r):return r.name.to_lower()==character_name.to_lower()):
			_sound("deny"); _show(page,"Ya existe un personaje con ese nombre."); return
		var appearance:=Look.normalized(cls,req.appearance)
		if appearance.is_empty(): appearance=Look.defaults(cls)
		if not _saving:
			ProjectSettings.set_setting("edran/temporary_character",{"classId":cls,"name":character_name,"difficulty":difficulty,"appearance":appearance})
			_launch(cls)
			return
		var created_id:=Roster.create(profile_root,cls,character_name,difficulty,appearance)
		if created_id.is_empty():
			_scan(); _sound("deny"); _show(page,"No se pudo crear el perfil; no se sobrescribió ningún guardado."); return
		_scan()
		if summaries.get(created_id,{}).get("status")!="saved":
			_sound("deny"); _show(page,"No se pudo verificar el nuevo perfil."); return
		selected=created_id
		_sound("confirm")
		_show("select")

func _exit_tree()->void:
	if is_instance_valid(_music):
		_music.stop()
		_music.stream=null

func _join_campaign(id:String)->void:
	if not _launch(id):
		_cancel_party()

func _cancel_party()->void:
	var party=get_tree().root.get_node_or_null("EdranParty")
	if party!=null:party.queue_free()
	if is_instance_valid(_room):_close_coop()

func _close_coop()->void:
	_room.queue_free()
	_room=null
	view.show()
	view.restore_focus()
	_sound("close")
