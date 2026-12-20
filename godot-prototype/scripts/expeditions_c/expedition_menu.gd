extends CanvasLayer
## Single-player overlay. The scene owns every command and checkpoint.
signal embark(class_index: int, start: String)
signal command(action: String)
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
const RoadDialogue = preload("res://scripts/roadside_c/dialogue.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Symbols = preload("res://scripts/ui/skill_symbols.gd")
const Art = preload("res://assets/edran_front_menu/refugio.svg")
const GOLD := Color("#edce91")
const SEA := Color("#8bcdb9")
var _symbols := Symbols.new()
var _frame: VBoxContainer
var _title: Label
var _note: Label
var _hero: Label
const Editor = preload("res://scripts/character_lobby/appearance_editor.gd")
const Stage = preload("res://scripts/character_lobby/lobby_stage.gd")
var _custom: HBoxContainer
var _editor: Editor
var _stage: Stage
var _portraits: Array[Button] = []
var _entry: OptionButton
var _selected := 0
var _cancel := ""
var _was_paused := false
const Interior = preload("res://scripts/ui/obsidian/menu.gd")
const Signs = preload("res://scripts/ui/obsidian/insignia.gd")
const Conversation = preload("res://scripts/ui/obsidian/conversation.gd")
const AdminMaps = preload("res://scripts/expeditions_c/admin_maps.gd")
var admin_maps: AdminMaps
var temporary := false
var show_admin: Callable
const Options = preload("res://scripts/ui/obsidian/adventure_options.gd")
var _card: PanelContainer
var _entry_theme: Theme
var _entry_box: StyleBox
var _in_game := false

func _ready() -> void:
	layer = 22
	Options.Settings.restore_display(get_tree())
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()
	var shade := ColorRect.new()
	shade.color = Color("#090e15df")
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var middle := CenterContainer.new()
	add_child(middle)
	middle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var card := PanelContainer.new()
	card.theme = Style.theme()
	card.add_theme_stylebox_override("panel", Style.box(Color("#101922"), Color("#957550"), 22, 2))
	middle.add_child(card)
	_card = card
	_entry_theme = card.theme
	_entry_box = card.get_theme_stylebox("panel")
	var scroll := ScrollContainer.new()
	scroll.follow_focus = true
	card.add_child(scroll)
	_frame = VBoxContainer.new()
	_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_frame.add_theme_constant_override("separation", 10)
	scroll.add_child(_frame)
	var fit := func():
		var room := get_viewport().get_visible_rect().size
		scroll.custom_minimum_size = Vector2(clampf(room.x-88,250,870), clampf(room.y-80,220,608))
		_frame.custom_minimum_size.x = minf(824, maxf(room.x-116,640))
	get_viewport().size_changed.connect(fit)
	fit.call()

# The class chooser reuses the shell. Restore its own original resources
# before rebuilding it, including after a paused or interrupted expedition.
func _set_in_game(value: bool) -> void:
	if _in_game == value:
		return
	_in_game = value
	if _in_game:
		Interior.Jade.mount(_card,22)
		return
	Interior.Jade.restore(_card,_entry_theme,_entry_box)

func _interior_header(heading: String, subtitle: String) -> void:
	_title = Interior.label(_frame,heading)
	Interior.Jade.heading(_title,36)
	Interior.label(_frame,subtitle,Interior.MUTED,16)
	_frame.add_child(HSeparator.new())
	_note = Label.new()
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.add_theme_color_override("font_color", Interior.GOOD)

func _begin(heading: String, subtitle: String, cancel: String) -> void:
	if not visible:
		_was_paused = get_tree().paused
		get_tree().paused = true
	_cancel = cancel
	for node in _frame.get_children():
		_frame.remove_child(node)
		node.queue_free()
	_portraits.clear()
	_custom = null
	_editor = null
	_stage = null
	show()
	_set_in_game(cancel != "title")
	if _in_game:
		_interior_header(heading,subtitle)
		return
	var banner := TextureRect.new()
	banner.texture = Art
	banner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	banner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	banner.custom_minimum_size.y = 80
	_frame.add_child(banner)
	var cover := ColorRect.new()
	cover.color = Color("#070c14ac")
	banner.add_child(cover)
	cover.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title = Style.label(cover, heading, GOLD, 30)
	_title.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Style.label(_frame, subtitle, Style.INK, 16)
	_note = Label.new()
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.add_theme_color_override("font_color", SEA)

func _buttons(columns: int) -> GridContainer:
	var grid := GridContainer.new()
	grid.columns = columns
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	_frame.add_child(grid)
	return grid

func _action(parent: Control, text: String, action: String, enabled: bool = true) -> Button:
	var button := Style.button(parent, text, func(): command.emit(action))
	button.disabled = not enabled
	return button

func _emphasize(button: Button) -> void:
	if _in_game:
		Interior.Jade.action(button)
		return
	button.add_theme_stylebox_override("normal", Style.box(Color("#1a423e"), SEA, 10))
	button.add_theme_color_override("font_color", Color("#dcfff2"))

func traveler(data: Dictionary) -> void:
	_begin("Encuentros del camino","Una historia de la región","close")
	RoadDialogue.present(_frame,data,func(): command.emit("close"))
	_finish()

func _finish() -> void:
	_frame.add_child(_note)
	(_frame.get_parent() as ScrollContainer).scroll_vertical = 0

func choose(can_resume: bool, can_legacy: bool = false, full_available: bool = false) -> void:
	_begin("E D R A N    /    Expediciones", "Elegí una clase y un punto de partida. El personaje de campaña queda separado.", "title")
	var heroes := _buttons(7)
	for i in Classes.IDS.size():
		var id: String = Classes.IDS[i]
		var info := Classes.definition(id)
		var button := Style.button(heroes, info.name, _choose_class.bind(i))
		button.icon = _symbols.class_icon(id)
		button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		button.custom_minimum_size.y = 78
		button.add_theme_font_size_override("font_size", 14)
		button.add_theme_constant_override("icon_max_width",36)
		button.tooltip_text = info.description
		_portraits.append(button)
	_hero = Style.label(_frame, "", SEA, 17)
	var customize := Style.button(_frame,"Personalizar personaje",_toggle_editor)
	customize.toggle_mode = true
	_custom = HBoxContainer.new()
	_frame.add_child(_custom)
	_custom.hide()
	_choose_class(_selected)
	_frame.add_child(HSeparator.new())
	Style.label(_frame, "D E S T I N O", GOLD, 14)
	_entry = OptionButton.new()
	_entry.custom_minimum_size.y = 44
	_frame.add_child(_entry)
	for hub in World.list_hubs():
		var region := World.get_region(hub.entryZone)
		var act: int = hub.actIndex
		_entry.add_item("Acto %s    ·    %s    ·    Nivel %d" % [["I","II","III","IV","V"][act], region.name, act*14+1])
		_entry.set_item_metadata(_entry.item_count-1,hub.id)
	_entry.select(0)
	if temporary:
		_title.text = "Admin · Exploración temporal"
		_entry.hide()
		admin_maps = AdminMaps.new()
		_frame.add_child(admin_maps)
		var launch := Style.button(_frame,"Iniciar prueba sin guardado",func():
			embark.emit(_selected,str(admin_maps.destination.get_selected_metadata())))
		_emphasize(launch)
		_action(_frame,"Volver a portada","title")
		_finish()
		_portraits[_selected].grab_focus()
		return
	var routes := _buttons(2)
	var hunt := Style.button(routes,"Comenzar en el campo",_embark.bind("field"))
	_emphasize(hunt)
	Style.button(routes,"Visitar el refugio",_embark.bind("hub"))
	Style.button(_frame,"Prueba de nivel 70    ·    Maestro    ·    Refugio del acto V y fisura extrema",_embark.bind("master"))
	var footer := _buttons(2)
	_action(footer,"Continuar expedición" if full_available else "Cargar personaje guardado","load",can_resume)
	if full_available and can_legacy:
		_action(footer,"Cargar personaje anterior (mundo nuevo)","load_character")
	_action(footer,"Volver a portada","title")
	_finish()
	_note.text = "Guardado integral en el refugio: conserva personaje, regiones, contratos y actividades. Los guardados de personaje anteriores pueden iniciar un mundo nuevo."
	_portraits[_selected].grab_focus()

func _choose_class(index: int) -> void:
	_selected = index
	for i in _portraits.size():
		var button := _portraits[i]
		if i == index:
			button.add_theme_stylebox_override("normal",Style.box(Color("#493421"),GOLD,7,2))
		else:
			button.remove_theme_stylebox_override("normal")
	var row := Classes.definition(Classes.IDS[index])
	_hero.text = "%s    ·    %s" % [row.name, row.description]
	if is_instance_valid(_editor):
		_editor.select_class(Classes.IDS[index])
		_preview_hero()

func appearance_for(cls: String) -> Dictionary:
	if is_instance_valid(_editor) and Classes.IDS[_selected]==cls:
		return _editor.value()
	return Editor.Look.defaults(cls)

func _toggle_editor() -> void:
	_custom.visible = not _custom.visible
	if is_instance_valid(_editor): return
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_custom.add_child(left)
	var panel := SubViewportContainer.new()
	panel.custom_minimum_size = Vector2(220,286)
	panel.stretch = true
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left.add_child(panel)
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.handle_input_locally = false
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	panel.add_child(viewport)
	_stage = Stage.new()
	viewport.add_child(_stage)
	var stage := _stage
	var resize := func(): stage.resize_view(Vector2(viewport.size))
	viewport.size_changed.connect(resize)
	resize.call()
	var turns := HBoxContainer.new()
	left.add_child(turns)
	for angle in [-45,45]:
		var turn := Style.button(turns,"‹ Girar" if angle<0 else "Girar ›",_stage.rotate_preview.bind(angle))
		turn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_editor = Editor.new()
	_editor.custom_minimum_size.x = 372
	_editor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_custom.add_child(_editor)
	_editor.select_class(Classes.IDS[_selected])
	_editor.changed.connect(_preview_hero)
	_preview_hero()

func _preview_hero() -> void:
	var cls: String = Classes.IDS[_selected]
	_stage.set_roster([{"id":cls,"classId":cls,"status":"preview","appearance":_editor.value(),"worn":_editor.worn()}],cls,false,true)

func _embark(kind: String) -> void:
	var id: String = _entry.get_item_metadata(_entry.selected)
	if kind == "master":
		id = "master"
	elif kind == "field":
		id = World.get_hub(id).entryZone
	embark.emit(_selected,id)

func _objectives(model: Dictionary) -> void:
	Interior.label(_frame,"C O N T R A T O S    ·    sólo esta expedición",GOLD,14)
	var row := _buttons(2)
	var options := OptionButton.new()
	options.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(options)
	options.add_item("Sin seguimiento")
	options.set_item_metadata(0,"")
	for id in model.objectives:
		var item: Dictionary = model.objectives[id]
		var amount := "Cobrar" if item.ready else "%d/%d" % [item.count,item.goal]
		options.add_item("%d. %s   ·   %s" % [item.number,item.label,amount])
		options.set_item_metadata(options.item_count-1,id)
		if id == model.pinned:
			options.select(options.item_count-1)
	var follow := Style.button(row,"Seguir objetivo",func():
		command.emit("track/" + str(options.get_selected_metadata())))
	follow.disabled = not model.idle
	Interior.label(_frame,"La brújula busca rutas regionales. Los contratos se cobran en el refugio.",Interior.MUTED,14)

func confirm_extreme(stones: int, limit_ms: int) -> void:
	_begin("Fisura extrema   ·   Nivel 1","Piedras disponibles   ·   %d" % stones,"pause")
	Interior.label(_frame,"La entrada cuesta una piedra. Tenés %d minutos para derrotar al Guardián." %
		floori(limit_ms/60000.0),Interior.INK,18)
	Interior.label(_frame,"Abandonar no devuelve la piedra. El nivel de la fisura es independiente de la dificultad.",Interior.MUTED)
	var buttons := _buttons(2)
	_action(buttons,"Cancelar","pause").grab_focus()
	_action(buttons,"Gastar 1 piedra y entrar","extreme",stones > 0)
	_finish()

func _pending(ledger: Dictionary) -> void:
	if ledger.pending > 0 or ledger.queued > 0:
		Interior.label(_frame,"Entregas pendientes de la expedición   ·   %d piezas y %d recibos en cola" % [
			ledger.pending,ledger.queued],GOLD,16)
		Interior.label(_frame,"Liberá espacio y volvé al juego para que se reintente la entrega antes de guardar.",Interior.MUTED,15)

func rift_result(report: Dictionary, gems: int, ledger: Dictionary) -> void:
	_begin("Fisura completada" if report.won else "Fisura sin completar",
		"%s    ·    Personaje de nivel %d    ·    Tiempo %s" % [report.mode,report.level,report.duration],"close")
	var panel := Interior.section(_frame,report.reason,false)
	if report.cost > 0:
		Interior.label(panel,"Piedras gastadas al entrar   ·   %d" % report.cost,Interior.MUTED,15)
	Interior.label(panel,report.reward,SEA if report.status == "paid" else GOLD,19)
	if not report.item.is_empty():
		Interior.label(panel,report.item,Interior.INK,17)
	if report.status == "unknown":
		Interior.label(panel,"El resultado no acredita por sí solo una recompensa. Revisá la sesión con el equipo.",Interior.MUTED)
	_pending(ledger)
	if gems > 0:
		Interior.label(_frame,"Premios de gema disponibles en total   ·   %d. Elegí una legendaria en XP de gemas." % gems,SEA,16)
	var choices := _buttons(2)
	var resume := _action(choices,"Volver al refugio    ·    Esc","close")
	_emphasize(resume)
	_action(choices,"Abrir oficios y mochila","pause")
	_finish()
	resume.grab_focus()
	_note.text = "Podés revisar este resultado desde Esc en el refugio durante esta expedición."

func pause_menu(model: Dictionary) -> void:
	var dead: bool = model.dead
	var summary := "%s    ·    Nivel %d    ·    %d de oro    ·    Mochila %d/%d" % [
		model.hero,model.level,model.gold,model.bag,model.capacity]
	if model.hub:
		summary += "    ·    Alijo %d" % model.stored
	_begin("Expedición interrumpida" if dead else model.region,
		summary,
		"" if dead else "close")
	var world: Dictionary = model.get("worldProgress",{})
	if not world.is_empty():
		Interior.label(_frame,"Exploración de esta expedición · Regiones visitadas %d/%d · Refugios %d · Bajas regionales %d" % [
			world.visitedRegions,world.accessibleRegions,world.visitedHubs,world.regionalDefeats],Interior.MUTED,15)
	if dead and not model.loss.is_empty():
		Interior.label(_frame,"%s   ·   %s   ·   %s   ·   %s" % [model.loss.mode,model.loss.reason,
			model.loss.duration,model.loss.reward],GOLD,18)
	if not dead:
		var session := _buttons(2)
		var resume := _action(session, "Continuar    ·    Esc", "close")
		Signs.mark(Interior.button(session,"Opciones",_open_options),"options")
		_emphasize(resume)
		resume.grab_focus()
		var common := _buttons(3)
		Signs.mark(_action(common,"Mochila · I","bag",model.idle),"inventory")
		Signs.mark(_action(common,"Habilidades · K","skills",model.idle),"skills")
		Signs.mark(_action(common,"Mapa · Tab","map",not model.nested),"world")
		if not model.objectives.is_empty():
			_objectives(model)
		if model.hub:
			if not model.destinations.is_empty():
				var row := _buttons(2)
				var options := OptionButton.new()
				options.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				row.add_child(options)
				for id in model.destinations:
					options.add_item(model.destinations[id].label)
					options.set_item_metadata(options.item_count-1,id)
					if id == model.destination:
						options.select(options.item_count-1)
				Style.button(row,"Marcar rumbo    ·    H",func():
					command.emit("guide/" + str(options.get_selected_metadata()))).disabled = not model.idle
			var dialogue: Dictionary = model.get("dialogue",{})
			if not dialogue.is_empty():
				Signs.mark(_action(_frame,"Hablar con "+str(dialogue.speaker),"talk",model.idle),"talk")
			Interior.label(_frame,"Oficios y progreso",Interior.ACCENT,18)
			var services := _buttons(3)
			for i in model.services.size():
				_action(services,model.services[i],"service/%d"%i,model.idle)
			Interior.label(_frame,"Actividades",Interior.ACCENT,18)
			var activities := _buttons(2)
			_action(activities,"Contratos","contracts",model.idle)
			_action(activities,"Logros y temporada","journal",model.idle)
			_action(activities,"Fisura normal","rift",model.idle)
			_action(activities,"Extrema · nivel 1 · 1 piedra","preview_extreme",model.extreme and model.idle)
			if model.report:
				_action(activities,"Última fisura","result")
			var requirement := "Piedras disponibles   ·   %d" % model.stones
			if not model.extreme:
				requirement += "    ·    La extrema requiere nivel 70, Maestro o superior y una piedra."
			Interior.label(_frame,requirement,Interior.MUTED,15)
			_pending(model.ledger)
		else:
			Interior.label(_frame,"Oficios y guardado disponibles en el refugio. H cambia el rumbo entre el rastro y el refugio.",Interior.MUTED)
	_frame.add_child(HSeparator.new())
	var footer := _buttons(3)
	if model.hub and not dead:
		_action(footer,"Guardar expedición","save",model.save)
	_action(footer,"Continuar expedición" if model.get("fullAvailable",false) else "Cargar personaje","ask_load",model.load)
	if model.get("fullAvailable",false) and model.get("legacyLoad",false):
		_action(footer,"Personaje anterior (mundo nuevo)","ask_load_character")
	var fresh := _action(footer,"Nueva expedición","ask_new")
	_action(footer,"Portada","ask_title")
	_finish()
	if dead:
		fresh.grab_focus()
		_note.text = "Caíste en combate. Iniciá otra expedición o recuperá tu último guardado."
	elif not model.idle:
		_note.text = "Terminá el movimiento actual antes de usar un servicio."
	elif model.hub and not model.save:
		_note.text = "Para guardar, cerrá los servicios y dejá que terminen las acciones, efectos y recargas."
	else:
		_note.text = "WASD · moverse     F o clic · ataque     1–6 · habilidades     Espacio · esquiva     Q · poción     E · interactuar"

func _open_options() -> void:
	_begin("Opciones","Sonido, pantalla y ambiente · Esc para volver","pause")
	var page := Options.new()
	_frame.add_child(page)
	page.build(func(): command.emit("pause"))
	if show_admin.is_valid(): show_admin.call(page)
	_finish()
	page.focus_first()

func ambient_dialogue(dialogue: Dictionary) -> void:
	_begin(str(dialogue.speaker),"Conversación en el refugio","pause")
	var card := Interior.section(_frame,str(dialogue.service))
	var words := Conversation.speaker(card,dialogue.npcId,"En el puesto",dialogue.speaker)
	for line in dialogue.lines:
		Interior.label(words,str(line),Interior.INK,18)
	var choices := _buttons(2)
	Signs.mark(_action(choices,"Volver a la pausa","pause"),"back").grab_focus()
	var direct := _action(choices,"Abrir puesto","contact/"+str(dialogue.post))
	_emphasize(direct)
	_finish()

func ask(action: String) -> void:
	_begin("Confirmar", "Se abandonará la expedición actual. Perderás los cambios sin guardar. El personaje anterior inicia un mundo nuevo." if action=="load_character" else "Se abandonará la expedición actual. Perderás los cambios sin guardar.", "pause")
	var choices := _buttons(2)
	_action(choices,"Cancelar","pause").grab_focus()
	_action(choices,{"load":"Cargar guardado","load_character":"Cargar personaje anterior","new":"Empezar de nuevo","title":"Volver a portada"}[action],action)
	_finish()

func notice(message: String) -> void:
	_note.text = message

func close() -> void:
	if not visible:
		return
	hide()
	get_tree().paused = _was_paused
	if is_instance_valid(_custom):
		_custom.queue_free()
		_custom = null
		_editor = null
		_stage = null

func _input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		if not _cancel.is_empty():
			command.emit(_cancel)

func _exit_tree() -> void:
	if visible:
		get_tree().paused = _was_paused
