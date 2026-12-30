extends VBoxContainer
## Local draft only. Does not allocate a character ID, save or start the game.
signal class_changed(class_id:String)
signal state_changed
signal appearance_changed
signal gesture_requested(clip: String)
const Editor = preload("res://scripts/character_lobby/appearance_editor.gd")
var _editor := Editor.new()
var _customize: Button
const Catalog=preload("res://scripts/class_presentation/catalog.gd")
const SKILL_PATH="res://scripts/skill_core/skill_catalog.gd"
var _skills_catalog:Script
const Model=preload("res://scripts/character_lobby/lobby_model.gd")
const Style=preload("res://scripts/character_lobby/lobby_theme.gd")
const DIFFICULTIES:=["Normal","Difícil","Experto","Maestro"]
const NAME_LIMIT:=32
var _model:Dictionary={}
var _class_id:=""
var _draft_name:=""
var _difficulty:=0
var _review:Dictionary={}
var _pending:=false
var _building:=false
var _choices:Dictionary={}
var _grid:GridContainer
var _form:VBoxContainer
var _review_box:VBoxContainer
var _role:Label
var _description:Label
var _skill_lines:Label
var _availability:Label
var _name_edit:LineEdit
var _difficulty_pick:OptionButton
var _review_summary:Label
var _review_notice:Label
var _skills:Array[Dictionary]=[]

func _ready() -> void:
	custom_minimum_size.x=394
	add_theme_constant_override("separation",4)
	var scroll:=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus=true
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	add_child(scroll)
	var page:=VBoxContainer.new()
	page.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	page.add_theme_constant_override("separation",6)
	scroll.add_child(page)
	_form=VBoxContainer.new()
	_form.add_theme_constant_override("separation",5)
	page.add_child(_form)
	Style.label(_form,"1  ·  ELEGÍ UNA CLASE",14,Style.GOLD)
	_grid=GridContainer.new()
	_grid.columns=4
	_grid.add_theme_constant_override("h_separation",4)
	_grid.add_theme_constant_override("v_separation",4)
	_form.add_child(_grid)
	_role=Style.label(_form,"",16,Style.GOLD)
	_description=Style.label(_form,"",14,Style.INK,true)
	_description.max_lines_visible=2
	_skill_lines=Style.label(_form,"",14,Style.MUTED,true)
	_skill_lines.max_lines_visible=2
	_availability=Style.label(_form,"",13,Style.GOLD,true)
	_availability.max_lines_visible=2
	_form.add_child(HSeparator.new())
	_customize = Style.button(_form,"",_toggle_customization)
	_customize.add_theme_color_override("font_color",Style.GOLD)
	_customize.toggle_mode = true
	_form.add_child(_editor)
	_editor.changed.connect(appearance_changed.emit)
	_editor.gesture_requested.connect(gesture_requested.emit)
	_form.add_child(HSeparator.new())
	Style.label(_form,"3  ·  IDENTIDAD Y DIFICULTAD",14,Style.GOLD)
	_name_edit=LineEdit.new()
	_name_edit.placeholder_text="Nombre del aventurero (1–32)"
	_name_edit.max_length=NAME_LIMIT
	_name_edit.custom_minimum_size.y=36
	_name_edit.add_theme_stylebox_override("normal",Style.box(Style.BG,Style.LINE,1,6))
	_name_edit.add_theme_stylebox_override("focus",Style.box(Color.TRANSPARENT,Style.GOLD,2,6))
	_name_edit.add_theme_color_override("font_color",Style.INK)
	_form.add_child(_name_edit)
	_name_edit.text_changed.connect(_on_name)
	var difficulty_row:=HBoxContainer.new()
	_form.add_child(difficulty_row)
	var label:=Style.label(difficulty_row,"Dificultad inicial",14)
	label.custom_minimum_size.x=124
	_difficulty_pick=OptionButton.new()
	_difficulty_pick.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_difficulty_pick.custom_minimum_size.y=36
	for i in DIFFICULTIES.size(): _difficulty_pick.add_item(DIFFICULTIES[i],i)
	difficulty_row.add_child(_difficulty_pick)
	_difficulty_pick.item_selected.connect(_on_difficulty)
	_review_box=VBoxContainer.new()
	_review_box.add_theme_constant_override("separation",10)
	page.add_child(_review_box)
	Style.label(_review_box,"4  ·  REVISÁ TU JURAMENTO",19,Style.GOLD)
	_review_summary=Style.label(_review_box,"",17,Style.INK,true)
	_review_notice=Style.label(_review_box,"La solicitud se envía a la autoridad. La creación no se confirma hasta su respuesta.",15,Style.MUTED,true)
	_review_box.hide()

func configure(model:Dictionary,reset:bool) -> void:
	var changed:=_model!=model
	var was_pending:=_pending
	_model=model.duplicate(true)
	_pending=false
	if reset:
		_editor.clear_drafts()
		_customize.set_pressed_no_signal(false)
		_class_id=""
		_draft_name=""
		_difficulty=0
		_review.clear()
	elif changed or was_pending:
		# Any authority refresh closes a stale confirmation; the draft stays.
		_review.clear()
	var rows:Array=_model.get("classes",[])
	if not _class_id in rows.map(func(c):return c.id):
		_class_id=""
		for candidate in rows:
			if _class_available(candidate.id): _class_id=candidate.id; break
		if _class_id.is_empty() and not rows.is_empty(): _class_id=rows[0].id
	var allowed:=difficulty_indices()
	if not _difficulty in allowed: _difficulty=allowed[0] if not allowed.is_empty() else -1
	_render()

func difficulty_indices() -> Array:
	# Safe default for older authorities; expose only supplied initial difficulties.
	return _model.get("capabilities",{}).get("difficultyIndices",[0])

func _class_available(id:String) -> bool:
	if not id in _model.get("classes",[]).map(func(row): return row.id): return false
	var caps:Dictionary=_model.get("capabilities",{})
	if not Model.creation_allowed(_model): return false
	if caps.has("creatableClassIds") and not id in caps.creatableClassIds: return false
	# Until A opts in with both explicit checked classes and multi support, a
	# class with ANY existing row (including blocked) cannot be overwritten.
	if not (caps.get("multiplePerClass",false) and caps.has("creatableClassIds")):
		for row in _model.get("characters",[]):
			if row.classId==id: return false
	return true

func _status_allows_submit() -> bool:
	var status:String=_model.get("status","loading")
	# A may return a recoverable error with an explicit permission to retry.
	return Model.ready_status(status) or (status=="error" and _model.get("capabilities",{}).get("canCreate",false))

func _on_name(value:String) -> void:
	if _building or _pending or not _review.is_empty(): return
	_draft_name=value
	state_changed.emit()

func _on_difficulty(index:int) -> void:
	if _building or _pending or not _review.is_empty(): return
	var chosen:=_difficulty_pick.get_item_id(index)
	if chosen not in difficulty_indices(): return
	_difficulty=chosen
	state_changed.emit()

func choose_class(id:String) -> bool:
	if _pending or not _review.is_empty() or id==_class_id or not _choices.has(id): return false
	_class_id=id
	_render()
	class_changed.emit(id)
	state_changed.emit()
	return true

func change_class(delta:int) -> bool:
	var list:Array=_model.get("classes",[]).map(func(row):return row.id)
	if list.is_empty(): return false
	return choose_class(list[posmod(list.find(_class_id)+delta,list.size())])

func set_draft_name(value:String) -> bool:
	if _pending or not _review.is_empty() or not Model.text_value(value,NAME_LIMIT,true): return false
	_draft_name=value
	_name_edit.text=value
	state_changed.emit()
	return true

func choose_difficulty(index:int) -> bool:
	if _pending or not _review.is_empty() or index not in difficulty_indices(): return false
	_difficulty=index
	_difficulty_pick.select(index)
	state_changed.emit()
	return true

func can_review() -> bool:
	return not _pending and _review.is_empty() and _status_allows_submit() and _class_available(_class_id) and Model.text_value(_draft_name.strip_edges(),NAME_LIMIT) and _difficulty in difficulty_indices()

func _toggle_customization() -> void:
	_show_customization()
	if _editor.visible: _customize.grab_focus()
	appearance_changed.emit()

func _show_customization() -> void:
	_customize.disabled = _class_id.is_empty() or _pending
	_editor.visible = _customize.button_pressed and not _class_id.is_empty()
	_customize.text = "2  ·  Listo, volver a identidad   ▴" if _editor.visible else "2  ·  Personalizar sexo, linaje y ropa   ▾"
	_description.visible = not _editor.visible
	_skill_lines.visible = not _editor.visible

func customizing() -> bool:
	return _editor.visible and not is_reviewing()

func allow_preview(enabled: bool) -> void:
	_editor.allow_preview(enabled)

func look() -> Dictionary:
	return _editor.value() if not _class_id.is_empty() else {}

func preview_slots() -> Array:
	return _editor.worn() if _editor.visible and not is_reviewing() else []

func start_review() -> bool:
	if not can_review(): return false
	var draft := look()
	if not Editor.Look.valid(_class_id,draft): return false
	# Empty is the original creation request for a default class appearance.
	if draft==Editor.Look.defaults(_class_id): draft = {}
	_review={"name":_draft_name.strip_edges(),"classId":_class_id,"difficultyIndex":_difficulty,"appearance":draft,"revision":_model.revision}
	_render()
	appearance_changed.emit()
	state_changed.emit()
	return true

func edit_review() -> bool:
	if _review.is_empty() or _pending: return false
	_review.clear()
	_render()
	state_changed.emit()
	_name_edit.grab_focus()
	appearance_changed.emit()
	return true

func review_request() -> Dictionary:
	if _pending or _review.is_empty() or not _status_allows_submit() or _review.revision!=_model.revision or not _class_available(_review.classId) or _review.difficultyIndex not in difficulty_indices(): return {}
	return _review.duplicate(true)

func is_reviewing() -> bool: return not _review.is_empty()
func selected_class() -> String: return _class_id

func mark_pending() -> void:
	_pending=true
	_render()

func focus_initial() -> void:
	if _choices.has(_class_id): _choices[_class_id].grab_focus()
	else: _name_edit.grab_focus()

func _render() -> void:
	_building=true
	_editor.select_class(_class_id)
	_show_customization()
	var ids:Array=_model.get("classes",[]).map(func(row):return row.id)
	if ids!=_choices.keys():
		for child in _grid.get_children():
			_grid.remove_child(child)
			child.queue_free()
		_choices.clear()
		for row in _model.get("classes",[]):
			var b:=Style.button(_grid,row.name,func(): _click_class(row.id))
			b.custom_minimum_size=Vector2(91,33)
			b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
			b.toggle_mode=true
			b.tooltip_text=row.name
			b.add_theme_font_size_override("font_size",13)
			_choices[row.id]=b
	for id in _choices:
		var b:Button=_choices[id]
		b.set_pressed_no_signal(id==_class_id)
		b.disabled=_pending
		b.tooltip_text=Catalog.describe(id).name+(" · disponible para creación" if _class_available(id) else " · sólo previsualización")
	var row:Dictionary={}
	for info in _model.get("classes",[]):
		if info.id==_class_id: row=info; break
	_role.text="%s  /  %s"%[row.name,row.roleLabel] if not row.is_empty() else "No hay clases disponibles"
	_description.text=row.get("description","Esperando catálogo del proveedor.")
	_skills=[]
	if not row.is_empty():
		if _skills_catalog==null: _skills_catalog=load(SKILL_PATH) as Script
		for skill in _skills_catalog.list_for_class(_class_id).slice(0,2):
			_skills.append({"id":skill.id,"name":skill.name,"unlockLevel":skill.unlockLevel})
	var samples:Array=[]
	for skill in _skills: samples.append("%s · Nv. %d"%[skill.name,skill.unlockLevel])
	_skill_lines.text="Primeras habilidades: "+ "  /  ".join(samples) if not samples.is_empty() else "Habilidades: no disponibles"
	_availability.text="Disponible para creación." if _class_available(_class_id) else "Sólo vista previa · creación no disponible para esta clase."
	if _model.get("characters",[]).size()>=Model.max_characters(_model):
		_availability.text="Cupo completo · volvé al salón para gestionar tus personajes."
	_name_edit.text=_draft_name
	_name_edit.editable=not _pending
	_name_edit.tooltip_text="Nombre local; no se guarda hasta validar la solicitud."
	var allowed:=difficulty_indices()
	for i in DIFFICULTIES.size(): _difficulty_pick.set_item_disabled(i,i not in allowed)
	_difficulty_pick.select(_difficulty)
	_difficulty_pick.disabled=_pending or allowed.is_empty()
	var review:=is_reviewing()
	_form.visible=not review
	_review_box.visible=review
	if review:
		_review_summary.text="Nombre: %s\nClase: %s\nDificultad: %s\nApariencia: %s"%[_review.name,Catalog.describe(_review.classId).name,DIFFICULTIES[_review.difficultyIndex],"de clase" if _review.appearance.is_empty() else "personalizada"]
		_review_summary.text+="\nSexo · "+str(Editor.Look.SEX_LABELS[Editor.Look.sex(_review.appearance)])
		_review_summary.text+="\nEstilo · "+str(Editor.Look.ATTIRE_LABELS[Editor.Look.attire(_review.appearance)])
		_review_summary.text+="\nLinaje · "+str(Editor.Look.Lineages.LOOKS[Editor.Look.lineage(_review.appearance)].name)
		_review_notice.text="Solicitud pendiente de respuesta del proveedor." if _pending else "Confirmá para enviar la solicitud. No se crea ni sobrescribe una partida desde esta vista."
	_building=false

func _click_class(id:String) -> void:
	for key in _choices: _choices[key].set_pressed_no_signal(key==_class_id)
	choose_class(id)

func inspection() -> Dictionary:
	return {"classId":_class_id,"name":_draft_name,"difficultyIndex":_difficulty,"skills":_skills.duplicate(true),"classAvailable":_class_available(_class_id),"classes":_choices.keys(),"review":_review.duplicate(true),"pending":_pending,"canReview":can_review(),"nameRect":_name_edit.get_global_rect(),"difficultyRect":_difficulty_pick.get_global_rect(),"formVisible":_form.visible,"reviewVisible":_review_box.visible}
