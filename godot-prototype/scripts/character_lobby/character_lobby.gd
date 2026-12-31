extends Control
## A owns the roster, revision, selectedId and all scene/profile effects.
signal action_requested(request:Dictionary)
const Model = preload("res://scripts/character_lobby/lobby_model.gd")
const Catalog = preload("res://scripts/class_presentation/catalog.gd")
const Stage = preload("res://scripts/character_lobby/lobby_stage.gd")
const Style = preload("res://scripts/character_lobby/lobby_theme.gd")
const Creation = preload("res://scripts/character_lobby/creation_panel.gd")
const Feedback = preload("res://scripts/ui_feedback_view/ui_feedback.gd")
const PAGE_SIZE:=7
var _model:Dictionary={}
var _page:=0
var _list_only:=false
var _pending:Dictionary={}
var _delete_review:Dictionary={}
const Editor = preload("res://scripts/character_lobby/appearance_editor.gd")
var _edit:Button
var _editing:=false
var _edit_panel:=ScrollContainer.new()
var _editor:=Editor.new()
var _delete:Button
var _delete_overlay:Control
var _delete_name:Label
var _delete_id:Label
var _delete_cancel:Button
var _delete_confirm:Button
var _roster_count:Label
var _feedback:WeakRef
var _sound_sequence:=0
var _rows:Dictionary={}
var _status:Label
var _stage_title:Label
var _stage_help:Label
var _stage_host:SubViewportContainer
var _viewport:SubViewport
var _stage:Node3D
var _fallback:VBoxContainer
var _fallback_portrait:TextureRect
var _fallback_text:Label
var _preview_toggle:Button
var _roster:VBoxContainer
var _page_label:Label
var _previous:Button
var _next:Button
var _portrait:TextureRect
var _name_label:Label
var _details:Label
var _enter:Button
var _open_create:Button
var _back:Button
var _body:HBoxContainer
var _title:Label
var _subtitle:Label
var _select_left:VBoxContainer
var _select_right:VBoxContainer
var _footer:HBoxContainer
var _creation:VBoxContainer
var _rotate_bar:HBoxContainer
var _rotate_left:Button
var _rotate_right:Button
var _class_previous:Button
var _class_next:Button

func _ready() -> void:
	theme=Style.theme()
	var background:=ColorRect.new()
	background.color=Style.BG
	background.draw.connect(Style.Jade.landscape.bind(background))
	background.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin:=MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+side,14)
	var frame:=VBoxContainer.new()
	frame.add_theme_constant_override("separation",8)
	margin.add_child(frame)
	_title=Style.label(frame,"EDRAN  /  EL SALÓN DEL JURAMENTO",24,Style.GOLD)
	Style.Jade.plaque(_title,24)
	_subtitle=Style.label(frame,"Tus aventureros · Cada pedestal pertenece a una partida real.",14,Style.MUTED)
	frame.add_child(HSeparator.new())
	_body=HBoxContainer.new()
	_body.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_body.add_theme_constant_override("separation",12)
	frame.add_child(_body)
	_select_left=VBoxContainer.new()
	_select_left.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_select_left.add_theme_constant_override("separation",5)
	_body.add_child(_select_left)
	var toolbar:=HBoxContainer.new()
	_select_left.add_child(toolbar)
	_stage_title=Style.label(toolbar,"Siete pedestales · 0 ocupados",15,Style.GOLD)
	_stage_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_preview_toggle=Style.button(toolbar,"Vista de lista",_toggle_preview)
	var stage_panel:=PanelContainer.new()
	stage_panel.size_flags_vertical=Control.SIZE_EXPAND_FILL
	stage_panel.custom_minimum_size.y=200
	stage_panel.add_theme_stylebox_override("panel",Style.box(Color("#17212a"),Style.LINE,1,4))
	_select_left.add_child(stage_panel)
	_stage_host=SubViewportContainer.new()
	_stage_host.stretch=true
	_stage_host.mouse_filter=Control.MOUSE_FILTER_STOP
	stage_panel.add_child(_stage_host)
	_stage_host.gui_input.connect(_stage_input)
	_stage_host.resized.connect(_resize_stage)
	_fallback=VBoxContainer.new()
	_fallback.alignment=BoxContainer.ALIGNMENT_CENTER
	stage_panel.add_child(_fallback)
	_fallback_portrait=Style.portrait(_fallback,180)
	_fallback_portrait.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	_fallback_text=Style.label(_fallback,"No hay aventureros.",16,Style.MUTED,true)
	_fallback_text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_stage_help=Style.label(_select_left,"Clic en un personaje • Tab / flechas, Enter para seleccionar",13,Style.MUTED)
	_rotate_bar=HBoxContainer.new()
	_select_left.add_child(_rotate_bar)
	_class_previous=Style.button(_rotate_bar,"‹ Clase",func(): _creation.change_class(-1))
	_rotate_left=Style.button(_rotate_bar,"↶ 45°",func(): rotate_preview(-45.0))
	_rotate_right=Style.button(_rotate_bar,"↷ 45°",func(): rotate_preview(45.0))
	_class_next=Style.button(_rotate_bar,"Clase ›",func(): _creation.change_class(1))
	_rotate_bar.hide()
	_select_right=VBoxContainer.new()
	_select_right.custom_minimum_size.x=288
	_select_right.add_theme_constant_override("separation",6)
	_body.add_child(_select_right)
	var details_panel:=PanelContainer.new()
	_select_right.add_child(details_panel)
	var details_row:=HBoxContainer.new()
	details_panel.add_child(details_row)
	_portrait=Style.portrait(details_row,62)
	var details_stack:=VBoxContainer.new()
	details_stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	details_row.add_child(details_stack)
	_name_label=Style.label(details_stack,"Sin selección",18,Style.GOLD)
	_details=Style.label(details_stack,"Creá un personaje para empezar.",14,Style.MUTED,true)
	_details.max_lines_visible=3
	_details.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	_roster_count=Style.label(_select_right,"AVENTUREROS GUARDADOS · 0/12",13,Style.GOLD)
	var scroll:=ScrollContainer.new()
	scroll.follow_focus=true
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_select_right.add_child(scroll)
	_roster=VBoxContainer.new()
	_roster.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_roster.add_theme_constant_override("separation",4)
	scroll.add_child(_roster)
	var pages:=HBoxContainer.new()
	_select_right.add_child(pages)
	_previous=Style.button(pages,"‹",func(): change_page(-1))
	_previous.tooltip_text="Página anterior"
	_previous.custom_minimum_size.x=44
	_page_label=Style.label(pages,"Página 1 / 1",14,Style.MUTED)
	_page_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_page_label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_next=Style.button(pages,"›",func(): change_page(1))
	_next.tooltip_text="Página siguiente"
	_next.custom_minimum_size.x=44
	_edit_panel.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	_edit_panel.follow_focus=true
	_edit_panel.custom_minimum_size.x=394
	_body.add_child(_edit_panel)
	_editor.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_edit_panel.add_child(_editor)
	_editor.changed.connect(_preview_edit)
	_editor.gesture_requested.connect(func(clip:String):
		if _editing and is_instance_valid(_stage): _stage.preview_gesture(clip)
	)
	_edit_panel.hide()
	_creation=Creation.new()
	_body.add_child(_creation)
	_creation.class_changed.connect(_on_creation_class)
	_creation.appearance_changed.connect(_update_doll)
	_creation.gesture_requested.connect(func(clip: String):
		if _model.get("mode")=="create" and is_instance_valid(_stage):
			_stage.preview_gesture(clip)
	)
	_creation.state_changed.connect(_update_buttons)
	_creation.hide()
	_status=Style.label(frame,"Esperando datos del proveedor…",14,Style.MUTED)
	_status.custom_minimum_size.y=20
	_footer=HBoxContainer.new()
	_footer.add_theme_constant_override("separation",8)
	frame.add_child(_footer)
	_back=Style.button(_footer,"Volver",func(): request_action("back"))
	_back.custom_minimum_size.x=110
	_delete=Style.button(_footer,"Eliminar",review_deletion)
	_delete.custom_minimum_size.x=112
	_delete.add_theme_stylebox_override("normal",Style.box(Color("#482e30"),Color("#946565"),1,6))
	_delete.tooltip_text="Solicitar archivo seguro del personaje seleccionado."
	_edit=Style.button(_footer,"Apariencia",_start_edit)
	_edit.tooltip_text="Cambiar sexo, rasgos y tintes del personaje elegido"
	var spacer:=Control.new()
	spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_footer.add_child(spacer)
	_open_create=Style.button(_footer,"Crear personaje",_secondary_pressed)
	_open_create.custom_minimum_size.x=170
	_enter=Style.button(_footer,"Entrar al Refugio",_primary_pressed)
	_enter.custom_minimum_size.x=180
	_enter.add_theme_stylebox_override("normal",Style.box(Color("#594832"),Style.GOLD,2,8))
	_build_delete_overlay()
	visibility_changed.connect(_on_visibility)
	if _model.get("mode")=="create": _creation.configure(_model,true)
	_render()
	_focus_initial()

func _on_visibility() -> void:
	if not is_node_ready(): return
	if is_visible_in_tree(): _render()
	else:
		_close_deletion(false)
		_release_stage()

func configure(model:Dictionary) -> bool:
	return refresh(model)

func refresh(model:Dictionary) -> bool:
	if not Model.validate(model): return false
	if not _model.is_empty() and model.revision<_model.revision: return false
	# Repeated delivery of an identical provider snapshot is a no-op, not a receipt.
	if model==_model: return true
	var old_selected:String=_model.get("selectedId","")
	var old_mode:String=_model.get("mode","")
	_editing=false
	_model=model.duplicate(true)
	_pending.clear()
	_close_deletion(false)
	if old_selected!=_model.selectedId:
		for i in _model.characters.size():
			if _model.characters[i].id==_model.selectedId: _page=i/PAGE_SIZE
	_page=clampi(_page,0,_page_count()-1)
	if is_node_ready():
		if _model.mode=="create": _creation.configure(_model,old_mode!="create")
		_render()
		if old_mode!=_model.mode: _focus_initial()
	return true

func bind_feedback(manager:Node) -> bool:
	if manager==null:
		_feedback=null
		return true
	if not is_instance_valid(manager) or not manager is Feedback: return false
	_feedback=weakref(manager)
	return true

func _sound(label:String) -> void:
	if _feedback==null: return
	var mgr=_feedback.get_ref()
	if not is_instance_valid(mgr): return
	_sound_sequence+=1
	mgr.consume({"id":"lobby:%d:%d"%[get_instance_id(),_sound_sequence],"kind":"section","nowMs":Time.get_ticks_msec(),"label":label})

func _page_count() -> int:
	return maxi(1,ceili(float(_model.get("characters",[]).size())/PAGE_SIZE))

func _current_rows() -> Array:
	return _model.get("characters",[]).slice(_page*PAGE_SIZE,(_page+1)*PAGE_SIZE)

func _selected_row() -> Dictionary:
	for row in _model.get("characters",[]):
		if row.id==_model.get("selectedId",""): return row
	return {}

func _active() -> bool:
	return not _model.is_empty() and Model.ready_status(_model.status) and _pending.is_empty() and _delete_review.is_empty()

func _preview_available() -> bool:
	return _model.get("capabilities",{}).get("preview3d",DisplayServer.get_name()!="headless")

func _start_edit() -> void:
	if not _active() or _editing or not _edit.visible or _edit.disabled: return
	_editing=true
	_editor.load_saved(_selected_row())
	_edit_panel.scroll_vertical=0
	_render()
	_editor._sex.grab_focus()

func _preview_edit() -> void:
	if not _editing or not is_instance_valid(_stage): return
	var row:=_selected_row()
	var reduced:bool=_model.capabilities.get("reducedMotion",false)
	_stage.set_roster([{"id":row.id,"classId":row.classId,"status":"preview","appearance":_editor.value(),"worn":_editor.worn()}],row.id,reduced,true)
	_editor.allow_preview(not reduced)

func _render_edit() -> void:
	var row:=_selected_row()
	_title.text="EDRAN  /  APARIENCIA"
	_subtitle.text="Se conservan el linaje, la clase, el equipo y el progreso."
	_stage_title.text=Catalog.describe(row.classId).name
	_status.text="Editando a %s · Aplicar guarda los cambios."%row.name
	_status.tooltip_text=_status.text
	_select_right.hide()
	_rotate_bar.show()
	_delete.hide()
	_open_create.hide()
	_back.text="Cancelar"
	_enter.text="Aplicar"
	var show_model:=_preview_available() and not _list_only and is_visible_in_tree()
	_stage_host.visible=show_model
	_fallback.visible=not show_model
	_rotate_left.disabled=not show_model
	_rotate_right.disabled=not show_model
	_preview_toggle.text="Ver retrato" if show_model else "Ver modelo 3D"
	_stage_help.text="Arrastrá para rotar." if show_model else "El retrato de clase no muestra la personalización."
	if show_model:
		_ensure_stage()
		_preview_edit()
	else:
		_release_stage()
		_editor.allow_preview(false)
	_update_buttons()

func _render() -> void:
	_edit_panel.visible=_editing
	_class_previous.visible=not _editing
	_class_next.visible=not _editing
	_edit.visible=not _editing and _model.get("mode")=="select" and _model.get("capabilities",{}).get("canEditAppearance",false)
	if _editing:
		_render_edit()
		return
	if _model.get("mode")=="create":
		_render_creation()
		return
	_title.text="EDRAN  /  EL SALÓN DEL JURAMENTO"
	_subtitle.text="Tus aventureros · Cada pedestal ocupado pertenece a una partida del proveedor."
	_select_right.show()
	_creation.hide()
	_rotate_bar.hide()
	_back.text="Volver"
	_open_create.show()
	_delete.show()
	_open_create.text="Crear personaje"
	_enter.text="Entrar al Refugio"
	var selected:=_selected_row()
	var roster:=_current_rows()
	var caps:Dictionary=_model.get("capabilities",{})
	var status:String=_model.get("status","loading")
	_stage_title.text="Siete pedestales · %d ocupados"%roster.size()
	_roster_count.text="AVENTUREROS GUARDADOS · %d/%d"%[_model.get("characters",[]).size(),Model.max_characters(_model)]
	_preview_toggle.disabled=not _preview_available()
	_preview_toggle.tooltip_text="3D no disponible; usá los retratos y la lista." if not _preview_available() else "Alternar presentación sin cambiar selección."
	_preview_toggle.text="Mostrar salón 3D" if _list_only or not _preview_available() else "Vista de lista"
	_refresh_rows(roster)
	var cls:String=selected.get("classId","")
	_portrait.texture=Catalog.visual(cls,"emblem").texture
	_fallback_portrait.texture=Catalog.visual(cls,"portrait").texture
	var hero:=Catalog.describe(cls)
	_name_label.text=selected.get("name","Sin selección")
	_name_label.tooltip_text=_name_label.text
	if selected.is_empty():
		_details.text="Creá un personaje para comenzar." if roster.is_empty() else "Elegí una partida de la lista."
		_fallback_text.text="Salón vacío · Creá un personaje." if roster.is_empty() else "Elegí un aventurero de la lista."
	else:
		var row_status:String={"saved":"Guardado","blocked":"Bloqueado · no se sobrescribirá","unavailable":"No disponible"}[selected.status]
		_details.text="%s · Nv. %d · Paragon %d\n%s · %s"%[hero.name,selected.level,selected.paragon,selected.difficultyLabel,row_status]
		_fallback_text.text="%s · %s · Retrato alternativo"%[selected.name,hero.name]
	_fallback_portrait.visible=not selected.is_empty()
	_status.text=_model.get("message","")
	if _status.text.is_empty():
		if status=="loading": _status.text="Cargando personajes…"
		elif status=="disabled": _status.text="Personajes no disponibles."
		elif status=="error": _status.text="No se pudieron cargar los personajes."
		elif not Model.ready_status(status): _status.text=status
		elif roster.is_empty(): _status.text="No hay partidas guardadas." if caps.get("canCreate",true) else "No hay partidas; creación no disponible según el proveedor."
		elif _model.get("characters",[]).size()>=Model.max_characters(_model): _status.text="Cupo completo. Seleccioná una partida guardada."
		elif not caps.get("canCreate",true): _status.text="Crear no disponible para este perfil."
		else: _status.text="Seleccioná una partida guardada o creá un aventurero."
	_status.tooltip_text=_status.text
	if _preview_available() and not _list_only and is_visible_in_tree():
		_ensure_stage()
		_stage.set_roster(roster,_model.get("selectedId",""),caps.get("reducedMotion",false))
		_stage_host.show()
		_fallback.hide()
		_stage_help.text="Clic en un personaje • Tab / flechas, Enter para seleccionar" if _stage.inspection().models==roster.size() else "Modelo faltante: se muestra retrato • Lista siempre disponible"
	else:
		_release_stage()
		_stage_host.hide()
		_fallback.show()
		_stage_help.text="Tab / flechas y Enter • Selección desde la lista."
	_page_label.text="Página %d / %d"%[_page+1,_page_count()]
	_previous.disabled=_page<=0
	_next.disabled=_page>=_page_count()-1
	_update_buttons()
	if _pending.get("kind")=="delete_character": _show_delete_pending()

func _refresh_rows(roster:Array) -> void:
	var ids:Array=roster.map(func(row):return row.id)
	if _rows.keys()!=ids:
		var old_focus:Control=get_viewport().gui_get_focus_owner()
		var focus_id:=""
		for id in _rows:
			if _rows[id]==old_focus: focus_id=id
		for ch in _roster.get_children():
			_roster.remove_child(ch)
			ch.queue_free()
		_rows.clear()
		for row in roster:
			var b:=Style.button(_roster,"",func(): _click_row(row.id))
			b.toggle_mode=true
			b.alignment=HORIZONTAL_ALIGNMENT_LEFT
			b.custom_minimum_size.y=44
			b.icon=Catalog.visual(row.classId).texture
			b.expand_icon=true
			b.add_theme_constant_override("icon_max_width",30)
			_rows[row.id]=b
		if not focus_id.is_empty() and _rows.has(focus_id): _rows[focus_id].grab_focus()
		elif not focus_id.is_empty() and not _rows.is_empty(): _rows.values()[0].grab_focus()
	for row in roster:
		var b:Button=_rows[row.id]
		b.icon=Catalog.visual(row.classId).texture
		b.text="%s\n%s · Nv. %d · %s"%[row.name,Catalog.describe(row.classId).name,row.level,{"saved":"Guardado","blocked":"Bloqueado","unavailable":"No disponible"}[row.status]]
		b.tooltip_text=b.text
		b.set_pressed_no_signal(row.id==_model.get("selectedId",""))

func _update_buttons() -> void:
	if _editing:
		_enter.disabled=not _active()
		_back.disabled=not _pending.is_empty()
		return
	_edit.disabled=not _active() or _selected_row().get("status")!="saved"
	if _model.get("mode")=="create":
		_delete.hide()
		var review:bool=_creation.is_reviewing()
		_enter.text="Confirmar creación" if review else "Revisar creación"
		_enter.disabled=not _pending.is_empty() or (not _creation.can_review() if not review else _creation.review_request().is_empty())
		_open_create.visible=review
		_open_create.text="Editar"
		_open_create.disabled=not _pending.is_empty()
		_class_previous.disabled=review or not _pending.is_empty() or _model.classes.size()<2
		_class_next.disabled=_class_previous.disabled
		_back.disabled=_pending.get("kind")=="back"
		return
	var active:=_active()
	var row:=_selected_row()
	_enter.disabled=not active or row.is_empty() or row.get("status")!="saved" or not _model.get("capabilities",{}).get("canEnter",true)
	_open_create.disabled=not active or not Model.creation_allowed(_model)
	_delete.disabled=not _can_review_deletion()
	_delete.tooltip_text="Confirmar archivo del personaje seleccionado." if not _delete.disabled else "Eliminar no disponible para este personaje o proveedor."
	_back.disabled=_model.is_empty() or _pending.get("kind")=="back" or not _delete_review.is_empty()
	_previous.disabled=_page<=0 or not _delete_review.is_empty()
	_next.disabled=_page>=_page_count()-1 or not _delete_review.is_empty()
	for id in _rows: _rows[id].disabled=_model.is_empty() or not Model.ready_status(_model.status) or not _delete_review.is_empty() or not _pending.is_empty()
	_open_create.add_theme_stylebox_override("normal",Style.box(Color("#594832"),Style.GOLD,2,8) if row.is_empty() else Style.box(Style.PANEL,Style.LINE,1,6))

func _focus_initial() -> void:
	if _model.get("mode")=="create":
		_creation.focus_initial()
		return
	if not _rows.is_empty():
		var selected:String=_model.get("selectedId","")
		var b:Button=_rows.get(selected,_rows.values()[0])
		if not b.disabled: b.grab_focus(); return
	if not _open_create.disabled: _open_create.grab_focus()
	elif not _back.disabled: _back.grab_focus()

func change_page(delta:int) -> bool:
	if _editing or _model.get("mode")=="create" or not _delete_review.is_empty() or not _pending.is_empty(): return false
	var target:=clampi(_page+delta,0,_page_count()-1)
	if target==_page: return false
	_page=target
	_render()
	_sound("Página de personajes")
	_focus_initial()
	return true

func set_list_only(value:bool) -> void:
	if _list_only==value: return
	_list_only=value
	if is_node_ready(): _render()

func _toggle_preview() -> void:
	if not _delete_review.is_empty(): return
	set_list_only(not _list_only)
	_sound("Vista de personajes")

func _ensure_stage() -> void:
	if is_instance_valid(_stage): return
	_viewport=SubViewport.new()
	_viewport.own_world_3d=true
	_viewport.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
	_viewport.handle_input_locally=false
	_stage_host.add_child(_viewport)
	_stage=Stage.new()
	_viewport.add_child(_stage)
	_viewport.size_changed.connect(_resize_stage)
	_resize_stage()

func _release_stage() -> void:
	if is_instance_valid(_viewport):
		_stage_host.remove_child(_viewport)
		_viewport.queue_free()
	_viewport=null
	_stage=null

func _resize_stage() -> void:
	if is_instance_valid(_stage): _stage.resize_view(Vector2(_viewport.size))

func _stage_input(event:InputEvent) -> void:
	if not is_instance_valid(_stage): return
	if _editing or _model.get("mode")=="create":
		if event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT:
			if rotate_preview(clampf(event.relative.x*0.6,-45.0,45.0)): accept_event()
		return
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed and not event.is_echo():
		var result:String=_stage.pick_at(event.position)
		if not result.is_empty():
			request_select_character(result)
			accept_event()

func _click_row(character_id:String) -> void:
	# A button's toggle is visual only; the provider must reflect selection.
	for id in _rows: _rows[id].set_pressed_no_signal(id==_model.get("selectedId",""))
	request_select_character(character_id)

func request_select_character(character_id:String) -> bool:
	if _editing or _model.get("mode")!="select" or not _active() or character_id==_model.selectedId: return false
	for row in _model.characters:
		if row.id==character_id:
			_sound("Seleccionar personaje")
			return _emit_request("select_character",{"characterId":character_id})
	return false

func request_action(kind:String) -> bool:
	if _model.is_empty(): return false
	if _editing:
		if kind!="back" or not _pending.is_empty(): return false
		_editing=false
		_render()
		_focus_initial()
		return true
	if kind=="back":
		if not _delete_review.is_empty(): return cancel_deletion()
		if _pending.get("kind")=="back": return false
		return _emit_request(kind,{})
	if _model.mode=="create":
		return confirm_creation() if kind=="create_character" else false
	if not _active(): return false
	if kind=="delete_character": return review_deletion()
	if kind=="open_create" and Model.creation_allowed(_model) and not _open_create.disabled: return _emit_request(kind,{})
	if kind=="enter_character" and not _enter.disabled: return _emit_request(kind,{"characterId":_model.selectedId})
	return false

func _emit_request(kind:String,fields:Dictionary) -> bool:
	var payload:=fields.duplicate(true)
	payload.merge({"kind":kind,"revision":_model.revision})
	_pending=payload.duplicate(true)
	if _model.mode=="create" and kind in ["create_character","back"]: _creation.mark_pending()
	_update_buttons()
	if kind=="delete_character": _show_delete_pending()
	action_requested.emit(payload)
	return true

func _unhandled_key_input(event:InputEvent) -> void:
	if is_visible_in_tree() and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE:
		# Navigation signals are synchronous: the receiver can remove this view.
		var viewport := get_viewport()
		if viewport == null: return
		viewport.set_input_as_handled()
		if _model.get("mode")=="create" and _creation.edit_review(): return
		request_action("back")

func inspection() -> Dictionary:
	var rects:Dictionary={}
	for id in _rows: rects[id]=_rows[id].get_global_rect()
	return {"creation":_creation.inspection() if _model.get("mode")=="create" else {},"model":_model.duplicate(true),"page":_page,"pageCount":_page_count(),"pending":_pending.duplicate(true),"rows":rects,"stage":_stage.inspection() if is_instance_valid(_stage) else {},"listOnly":_fallback.visible,"status":_status.text,"name":_name_label.text,"enterDisabled":_enter.disabled,"createDisabled":_open_create.disabled,"deleteDisabled":_delete.disabled,"deleteReview":_delete_review.duplicate(true),"deleteVisible":_delete_overlay.visible,"deleteRect":_delete.get_global_rect(),"deleteCancelRect":_delete_cancel.get_global_rect(),"deleteConfirmRect":_delete_confirm.get_global_rect(),"rosterCount":_model.get("characters",[]).size(),"maxCharacters":Model.max_characters(_model),"rosterLabel":_roster_count.text,"backRect":_back.get_global_rect(),"enterRect":_enter.get_global_rect(),"createRect":_open_create.get_global_rect(),"viewportRect":_stage_host.get_global_rect(),"focus":get_viewport().gui_get_focus_owner()!=null}

func _primary_pressed() -> void:
	if _editing:
		if _active():
			_emit_request("edit_appearance",{"characterId":_model.selectedId,"appearance":_editor.value()})
		return
	if _model.get("mode")=="create":
		if _creation.is_reviewing(): confirm_creation()
		else: review_creation()
	else: request_action("enter_character")

func _secondary_pressed() -> void:
	if _model.get("mode")=="create": _creation.edit_review()
	else: request_action("open_create")

func _update_doll() -> void:
	if not is_instance_valid(_stage) or _model.get("mode")!="create": return
	var cls: String = _creation.selected_class()
	var entries: Array = [] if cls.is_empty() else [{"id":cls,"classId":cls,"status":"preview","appearance":_creation.look(),"worn":_creation.preview_slots()}]
	var reduced: bool = _model.capabilities.get("reducedMotion",false)
	_stage.set_roster(entries,cls,reduced,true)
	_creation.allow_preview(not reduced)
	if not _creation.customizing(): _stage.preview_gesture("idle")

func _render_creation() -> void:
	_title.text="EDRAN  /  TALLER DEL JURAMENTO"
	_subtitle.text="Elegí una clase y prepará tu aventurero. La autoridad valida la creación."
	_select_right.hide()
	_creation.show()
	_rotate_bar.show()
	_back.text="Cancelar"
	var cls:String=_creation.selected_class()
	var hero:=Catalog.describe(cls)
	_stage_title.text=hero.get("name","Sin clase")+" · Vista previa"
	_preview_toggle.disabled=not _preview_available()
	_preview_toggle.text="Mostrar modelo 3D" if _list_only or not _preview_available() else "Vista de retrato"
	_preview_toggle.tooltip_text="Alternar modelo/retrato sin cambiar el borrador."
	_fallback_portrait.texture=Catalog.visual(cls,"portrait").texture
	_fallback_portrait.visible=not cls.is_empty()
	_fallback_text.text=hero.get("name","Sin clase")+" · Retrato de clase"
	if _preview_available() and not _list_only and is_visible_in_tree():
		_ensure_stage()
		_update_doll()
		_stage_host.show()
		_fallback.hide()
		var has_model:bool=_stage.inspection().models==1
		_rotate_left.disabled=not has_model
		_rotate_right.disabled=not has_model
		_stage_help.text="Arrastrá el modelo o usá los botones de giro." if has_model else "Modelo no disponible · retrato alternativo"
	else:
		_release_stage()
		_stage_host.hide()
		_fallback.show()
		_stage_help.text="Los tintes se ven en el modelo 3D y se guardan también desde este modo."
		_creation.allow_preview(false)
		_rotate_left.disabled=true
		_rotate_right.disabled=true
	var status:String=_model.status
	_status.text=_model.get("message","")
	if _status.text.is_empty():
		if status=="error": _status.text="Creación rechazada por el proveedor."
		elif status=="loading": _status.text="Cargando disponibilidad…"
		elif not Model.ready_status(status): _status.text=status
		else: _status.text="Borrador local · sin guardados ni cambios de personaje."
	_status.tooltip_text=_status.text
	_update_buttons()

func _on_creation_class(_class_id:String) -> void:
	_render_creation()
	_sound("Clase previsualizada")

func rotate_preview(degrees:float) -> bool:
	if (not _editing and _model.get("mode")!="create") or not is_finite(degrees) or not is_instance_valid(_stage): return false
	return _stage.rotate_preview(clampf(degrees,-180.0,180.0))

func review_creation() -> bool:
	if _model.get("mode")!="create" or not _pending.is_empty(): return false
	if not _creation.start_review(): return false
	_enter.grab_focus()
	return true

func confirm_creation() -> bool:
	if _model.get("mode")!="create" or not _pending.is_empty(): return false
	var fields:Dictionary=_creation.review_request()
	if fields.is_empty(): return false
	fields.erase("revision")
	return _emit_request("create_character",fields)

func _build_delete_overlay() -> void:
	_delete_overlay=Control.new()
	add_child(_delete_overlay)
	_delete_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_delete_overlay.mouse_filter=Control.MOUSE_FILTER_STOP
	var shade:=ColorRect.new()
	shade.color=Color(0.02,0.03,0.05,.87)
	_delete_overlay.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter=Control.MOUSE_FILTER_STOP
	var center:=CenterContainer.new()
	_delete_overlay.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter=Control.MOUSE_FILTER_STOP
	var panel:=PanelContainer.new()
	center.add_child(panel)
	panel.custom_minimum_size.x=454
	panel.add_theme_stylebox_override("panel",Style.box(Style.PANEL,Color("#cc9887"),2,16))
	var body:=VBoxContainer.new()
	panel.add_child(body)
	body.add_theme_constant_override("separation",9)
	Style.label(body,"¿Eliminar este personaje?",21,Style.GOLD)
	_delete_name=Style.label(body,"",17,Style.INK,true)
	_delete_id=Style.label(body,"",13,Style.MUTED,true)
	Style.label(body,"Se solicitará retirar este personaje del salón y archivarlo de forma recuperable. El proveedor debe validar y confirmar la operación.",15,Style.MUTED,true)
	var buttons:=HBoxContainer.new()
	body.add_child(buttons)
	_delete_cancel=Style.button(buttons,"Cancelar",cancel_deletion)
	_delete_cancel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_delete_confirm=Style.button(buttons,"Confirmar eliminación",confirm_deletion)
	_delete_confirm.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_delete_confirm.add_theme_stylebox_override("normal",Style.box(Color("#603a3c"),Color("#b67768"),2,6))
	for button in [_delete_cancel,_delete_confirm]:
		var other:Button=_delete_confirm if button==_delete_cancel else _delete_cancel
		for field in ["focus_neighbor_left","focus_neighbor_right","focus_neighbor_top","focus_neighbor_bottom","focus_next","focus_previous"]:
			button.set(field,button.get_path_to(other))
	_delete_overlay.hide()

func _can_review_deletion() -> bool:
	if _editing: return false
	var row:=_selected_row()
	return _model.get("mode")=="select" and _active() and _model.get("capabilities",{}).get("canDelete",false) and row.get("status")=="saved"

func review_deletion() -> bool:
	if not is_node_ready() or not _can_review_deletion(): return false
	var row:=_selected_row()
	_delete_review={"characterId":row.id,"name":row.name,"revision":_model.revision}
	_delete_name.text="Personaje: "+row.name
	_delete_name.tooltip_text=row.name
	_delete_id.text="ID: "+row.id
	_delete_id.tooltip_text=row.id
	_delete_overlay.show()
	_update_buttons()
	_delete_cancel.grab_focus()
	return true

func _close_deletion(restore_focus:bool) -> void:
	var was_open:=not _delete_review.is_empty()
	_delete_review.clear()
	if is_instance_valid(_delete_overlay): _delete_overlay.hide()
	if restore_focus and was_open and is_node_ready():
		_update_buttons()
		if not _delete.disabled: _delete.grab_focus()
		else: _focus_initial()

func cancel_deletion() -> bool:
	if _delete_review.is_empty(): return false
	_close_deletion(true)
	return true

func confirm_deletion() -> bool:
	if _delete_review.is_empty() or not _pending.is_empty(): return false
	var row:=_selected_row()
	var valid:bool=_model.get("mode")=="select" and Model.ready_status(_model.status) and _model.capabilities.get("canDelete",false) and row.get("status")=="saved" and row.id==_delete_review.characterId and row.name==_delete_review.name and _model.revision==_delete_review.revision
	if not valid:
		_close_deletion(true)
		return false
	var fields:Dictionary={"characterId":_delete_review.characterId,"name":_delete_review.name}
	_close_deletion(false)
	return _emit_request("delete_character",fields)

func _show_delete_pending() -> void:
	_status.text="Solicitud de eliminación enviada; esperando respuesta del proveedor…"
	_status.tooltip_text=_status.text

func _input(event:InputEvent) -> void:
	# Modal Escape cancels locally before GUI/navigation. Normal Escape stays
	# in A's _unhandled_key_input hotfix, not modified by 015D.
	if not (is_visible_in_tree() and event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_ESCAPE): return
	var viewport:=get_viewport()
	if viewport==null: return
	if not _delete_review.is_empty():
		viewport.set_input_as_handled()
		cancel_deletion()
	elif _model.get("mode")=="create" and viewport.gui_get_focus_owner() is LineEdit:
		# Godot LineEdit consumes Escape before _unhandled_key_input. Preserve
		# the lobby's back intent even when the creation name field has focus.
		viewport.set_input_as_handled()
		if not _creation.edit_review(): request_action("back")

func _exit_tree() -> void:
	_feedback=null
