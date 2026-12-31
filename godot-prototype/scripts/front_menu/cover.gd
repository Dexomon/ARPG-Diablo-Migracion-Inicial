extends Control

signal action_requested(request: Dictionary)
const Style = preload("../ui/obsidian/menu.gd")
const Classes = preload("../character/class_catalog.gd")
const BACKDROP = preload("../../assets/edran_front_menu/refugio.svg")
const MARK = preload("../../assets/edran_front_menu/edran.svg")
const STATES := ["ready","empty","corrupt","blocked","loading","disabled","error"]
const ACTIONS := {"continue":"Continuar","characters":"Personajes","campaign_net":"Campaña cooperativa","coop":"Entrenamiento en pareja","expedition":"Expediciones   ·   Nueva aventura","options":"Opciones","help":"Cómo jugar","quit":"Salir","credits":"Créditos"}
var model := {}
var buttons := {}
var summary := Label.new()
var actions := VBoxContainer.new()
var decision := HBoxContainer.new()
var cancel_button := Button.new()
var quit_revision := -1
var return_kind := "continue"

func _ready()->void:
	theme=Style.Jade.theme(true)
	var background:=TextureRect.new()
	background.texture=BACKDROP
	background.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var column:=VBoxContainer.new()
	add_child(column)
	column.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT)
	column.anchor_left=0.07
	column.anchor_right=0.07
	column.offset_left=0
	column.offset_right=358
	column.offset_top=-245
	column.offset_bottom=215
	column.add_theme_constant_override("separation",6)
	var logo:=TextureRect.new()
	logo.texture=MARK
	logo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	logo.custom_minimum_size.y=72
	column.add_child(logo)
	column.add_child(summary)
	summary.add_theme_color_override("font_color",Style.ACCENT)
	summary.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	summary.add_theme_font_override("font",Style.Jade.DISPLAY)
	summary.custom_minimum_size.y=48
	summary.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	summary.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	column.add_child(actions)
	actions.add_theme_constant_override("separation",4)
	for kind in ACTIONS:
		var b:=Button.new()
		b.text=ACTIONS[kind]
		b.custom_minimum_size.y=36
		b.add_theme_font_override("font",Style.Jade.DISPLAY)
		b.add_theme_font_size_override("font_size",18)
		if kind=="continue":
			Style.Jade.action(b)
		elif kind=="expedition":
			b.add_theme_stylebox_override("normal",Style.box(Color("#233e3e"),Color("#80b8a5"),10))
			b.tooltip_text="Siete clases · Botín y habilidades · Guardado separado de la campaña"
		elif kind=="credits":
			b.flat=true
		b.pressed.connect(_request.bind(kind))
		actions.add_child(b)
		buttons[kind]=b
	column.add_child(decision)
	cancel_button.text="Cancelar"
	decision.add_child(cancel_button)
	cancel_button.pressed.connect(_cancel)
	var yes:=Button.new()
	yes.text="Confirmar salida"
	decision.add_child(yes)
	yes.pressed.connect(_confirm_quit)
	_paint()

func configure(value:Dictionary)->bool:
	return refresh(value)

func refresh(value:Dictionary)->bool:
	if value.get("revision") is int and not model.is_empty() and value.revision<model.revision:return false
	var ok:=valid(value)
	model=value.duplicate(true) if ok else {}
	if is_node_ready():_paint()
	return ok

static func valid(v:Dictionary)->bool:
	if not v.get("revision") is int or v.revision<0 or v.get("status") not in STATES or not v.get("canContinue") is bool or not v.get("options") is Dictionary or not v.get("capabilities") is Dictionary or not v.get("lastCharacter") is Dictionary:return false
	var c:Dictionary=v.lastCharacter
	if c.is_empty():return not v.canContinue
	for key in ["id","name","difficultyLabel"]:
		if not c.get(key) is String or c[key].strip_edges().is_empty() or c[key].length()>128:return false
	return c.get("classId") in Classes.IDS and c.get("level") is int and c.level>=1 and c.level<=70 and (not v.canContinue or v.status=="ready")

func _paint()->void:
	quit_revision=-1
	decision.hide()
	actions.show()
	var state:String=model.get("status","disabled")
	var active:=state not in ["loading","disabled"]
	for kind in buttons:buttons[kind].disabled=not active
	buttons.expedition.visible=model.get("capabilities",{}).get("worldV2",false)==true
	buttons.expedition.disabled=not active or not buttons.expedition.visible
	buttons["continue"].disabled=not model.get("canContinue",false)
	var notes:={"empty":"Todavía no hay personajes.","corrupt":"El perfil no se pudo recuperar.","blocked":"El perfil está bloqueado.","loading":"Leyendo perfiles…","disabled":"Portada no disponible.","error":"No se pudo cargar el perfil."}
	if state=="ready" and not model.lastCharacter.is_empty():
		var c:Dictionary=model.lastCharacter
		summary.text="%s · %s\nNivel %d · %s" % [c.name,c.classId.capitalize(),c.level,c.difficultyLabel]
	else:summary.text=notes.get(state,"Elegí un personaje para empezar.")
	if is_visible_in_tree():restore_focus()

func restore_focus()->void:
	if buttons.has(return_kind) and not buttons[return_kind].disabled:buttons[return_kind].grab_focus()
	elif not buttons.characters.disabled:buttons.characters.grab_focus()

func _request(kind:String)->void:
	if model.is_empty() or not is_visible_in_tree() or buttons[kind].disabled or not actions.visible:return
	return_kind=kind
	if kind=="quit":
		quit_revision=model.revision
		actions.hide()
		decision.show()
		cancel_button.grab_focus()
	else:action_requested.emit({"kind":kind,"revision":model.revision})

func _cancel()->void:
	quit_revision=-1
	decision.hide()
	actions.show()
	restore_focus()

func _confirm_quit()->void:
	if quit_revision<0 or quit_revision!=model.get("revision") or not is_visible_in_tree():return
	_cancel()
	action_requested.emit({"kind":"quit","revision":model.revision})

func _unhandled_input(event:InputEvent)->void:
	if event.is_action_pressed("ui_cancel") and is_visible_in_tree() and not model.is_empty():
		var viewport := get_viewport()
		if viewport == null: return
		viewport.set_input_as_handled()
		if decision.visible:_cancel()
		elif not buttons.quit.disabled:_request("quit")
