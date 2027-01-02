extends CanvasLayer
## A owns pause and save; this panel requests actions, never writes profiles.
const Style = preload("res://scripts/ui/obsidian/menu.gd")
var panel: PanelContainer
const Friends=preload("res://scripts/coop/lobby.gd")
var world
var friends:Friends
var friends_button:Button
var resume: Callable
var save: Callable
var return_title: Callable
var admin_maps: Callable
var admin_warning := ""
var admin_snapshot: Callable
var admin_apply: Callable
const NormalAdmin = preload("res://scripts/ui/obsidian/normal_admin.gd")
var _admin: NormalAdmin
var _admin_button: Button
var context: Callable
var navigate: Callable
var destinations: Callable
var combat_mode: Callable
var set_combat_mode:Callable
var _combat_option:OptionButton
var _nav: Dictionary = {}
const Settings = preload("res://scripts/ui/menu_settings.gd")
var _resume: Button
var _save: Button
var _return: Button
var _message: Label
var _description: Label
var _pending := false

const Options = preload("res://scripts/ui/obsidian/adventure_options.gd")
const Signs = preload("res://scripts/ui/obsidian/insignia.gd")
var _home: VBoxContainer
var _options: Options
var _settings_button: Button
var _heading: Label
var _dismiss: Button
var _guide: VBoxContainer
var _guide_button: Button

func _links(parent: Control, heading: String, links: Array) -> VBoxContainer:
	var content := Style.section(parent,heading)
	for entry in links:
		var id: String = entry[0]
		var button := Style.button(content,entry[1],_navigate.bind(id))
		Signs.mark(button,id)
		_nav[id] = button
	return content

func _navigate(id: String) -> void:
	if navigate.is_valid():
		navigate.call(id)

func _ready() -> void:
	layer = 12
	Settings.restore_display(get_tree())
	panel = Style.panel(self)
	var body := Style.stack(panel,"Menú de aventura","Esc · continuar","")
	_heading = panel.find_child("MenuTitle",true,false) as Label
	_dismiss = _heading.get_parent().get_node("Dismiss") as Button
	_dismiss.pressed.disconnect(panel.hide)
	_dismiss.pressed.connect(func():
		if not back_to_pause(): panel.hide())
	_home = VBoxContainer.new()
	body.add_child(_home)
	_description = Style.label(_home,"",Style.MUTED,17)
	_description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_description.add_theme_font_override("font",Style.Jade.DISPLAY)
	var columns := GridContainer.new()
	columns.add_theme_constant_override("h_separation",14)
	_home.add_child(columns)
	columns.resized.connect(func(): columns.columns = 3 if columns.size.x >= 766 else 1)
	var session := Style.section(columns,"Partida")
	_resume = Style.button(session,"Continuar jugando",func():
		if resume.is_valid(): resume.call())
	Style.Jade.action(_resume)
	if world!=null:
		friends_button=Signs.mark(Style.button(session,"Amigos",_open_friends),"world")
		friends=Friends.new()
		friends.world=world
		body.add_child(friends)
		friends.hide()
	_save = Signs.mark(Style.button(session,"Guardar personaje",_save_now),"save")
	_settings_button = Signs.mark(Style.button(session,"Opciones",_open_settings),"options")
	if admin_snapshot.is_valid() and admin_apply.is_valid():
		_admin_button=Signs.mark(Style.button(session,"Admin · Mapas y niveles",_open_admin),"world")
	_guide_button = Signs.mark(Style.button(session,"Guía de controles",_toggle_guide),"help")
	_guide_button.toggle_mode = true
	_return = Signs.mark(Style.button(session,"Volver al menú principal",_request_return),"back")
	_message = Style.label(session,"",Style.ACCENT,15)
	_links(columns,"Personaje",[
		["inventory","Inventario · I"],["skills","Habilidades · K"],["sheet","Ficha · F1"],
		["atlas","Disciplinas · L"],["paragon","Paragon · P"],["progression","Progreso · F2"]])
	_links(columns,"Mundo y oficios",[
		["world","Mapa · G"],["local","Mapa local · Tab"],["journal","Diario · J"],
		["activities","Mazmorras · M"],["codex","Códice · B"],["workshop","Taller · T"],["cube","Cubo · C"]])
	if combat_mode.is_valid():
		var controls := HBoxContainer.new()
		_home.add_child(controls)
		var caption := Style.label(controls,"Modo de combate · F3",Style.ACCENT,16)
		caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_combat_option = OptionButton.new()
		_combat_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_combat_option.custom_minimum_size.y = 44
		for mode in ["Combate clásico","Combate manual móvil","Combate automático móvil"]:
			_combat_option.add_item(mode)
		_combat_option.tooltip_text = "F3 alterna estos modos. En manual, mantené F o clic izquierdo para atacar."
		_combat_option.item_selected.connect(func(i: int):
			if set_combat_mode.is_valid(): set_combat_mode.call(i))
		controls.add_child(_combat_option)
	_guide = Style.section(_home,"Guía de controles")
	(_guide.get_parent() as Control).hide()
	Style.label(_guide,"WASD · mover     Shift · correr     Espacio · esquivar     F o clic · atacar     1–6 · habilidades     Q · poción",Style.INK,15)
	Style.label(_guide,"E · hablar, recoger y entrar     I · equipo y gemas     K · cambiar habilidades en el Refugio     H · regreso desde campos",Style.INK,15)
	Style.label(_guide,"El círculo dorado del minimapa marca el siguiente edificio de campaña. Acercate a las piedras y pulsá E para activarlas. Seguí la ruta con Tab.",Style.MUTED,15)
	_options = Options.new()
	body.add_child(_options)
	_options.build(back_to_pause)
	if admin_snapshot.is_valid() and admin_apply.is_valid():
		Style.button(_options,"Admin · Mapas y niveles",_open_admin)
		_admin=NormalAdmin.new()
		_admin.snapshot=admin_snapshot
		_admin.apply=admin_apply
		body.add_child(_admin)
		_admin.build(back_to_pause)
		_admin.hide()
	elif admin_maps.is_valid(): _options.admin_action(admin_maps,admin_warning)
	_options.hide()
	panel.hide()
	Style.focus_when_open(panel,_resume)

func _toggle_guide() -> void:
	var card := _guide.get_parent() as Control
	card.visible = not card.visible
	if card.visible:
		var scroll := _home.get_parent().get_parent() as ScrollContainer
		scroll.ensure_control_visible.call_deferred(card)

func _open_friends()->void:
	if friends==null or not panel.visible:return
	_reset_return()
	_home.hide()
	_heading.text="Amigos"
	_heading.tooltip_text=_heading.text
	_dismiss.text="Volver · Esc"
	friends.show()
	friends.refresh()
	friends.focus_first()

func _open_settings() -> void:
	_reset_return()
	_home.hide()
	_heading.text = "Opciones"
	_heading.tooltip_text = _heading.text
	(_heading.get_child(0) as TextureRect).texture = Signs.tile("options")
	_dismiss.tooltip_text = "Volver sin aplicar los cambios pendientes"
	_dismiss.text = "Volver · Esc"
	_options.reload()
	_options.show()
	_options.focus_first()

func _open_admin() -> void:
	if not panel.visible or not is_instance_valid(_admin): return
	_reset_return()
	_home.hide()
	_options.hide()
	_heading.text="Admin · Partida normal"
	_heading.tooltip_text=_heading.text
	_dismiss.text="Volver · Esc"
	_admin.reload()
	_admin.show()
	_admin.level.get_line_edit().grab_focus()

func back_to_pause() -> bool:
	var from_friends:=friends!=null and friends.visible
	if not panel.visible or (not from_friends and not _options.visible and not (is_instance_valid(_admin) and _admin.visible)):
		return false
	if from_friends:
		friends.cancel()
		friends.hide()
	_home.show()
	_options.hide()
	if is_instance_valid(_admin): _admin.hide()
	_heading.text = "Menú de aventura"
	_heading.tooltip_text = _heading.text
	(_heading.get_child(0) as TextureRect).texture = Signs.tile("resume")
	_dismiss.tooltip_text = "Esc · continuar"
	_dismiss.text = "Cerrar · Esc"
	_refresh_context()
	if from_friends:friends_button.grab_focus()
	else:_settings_button.grab_focus()
	return true

func _reset_return() -> void:
	_pending = false
	_return.text = "Volver al menú principal"
	_message.text = ""

func _save_now() -> void:
	_reset_return()
	var ok: bool = save.is_valid() and save.call()
	_message.text = "Personaje guardado." if ok else "No se pudo guardar. El checkpoint anterior se conserva."

func toggle() -> void:
	if panel.visible:
		if not back_to_pause(): panel.hide()
		return
	_reset_return()
	if _combat_option != null: _combat_option.select(int(combat_mode.call()))
	_guide_button.set_pressed_no_signal(false)
	(_guide.get_parent() as Control).hide()
	_refresh_context()
	panel.show()
	back_to_pause()

func _refresh_context() -> void:
	var data: Dictionary = context.call() if context.is_valid() else {}
	if friends_button!=null:
		friends_button.disabled=not data.get("friends",false)
		friends_button.tooltip_text="" if not friends_button.disabled else "Necesitás un personaje guardado fuera de Admin y de una mazmorra."
	if _admin_button!=null and world!=null:_admin_button.disabled=world.party!=null
	_description.text = data.get("description","Partida normal")
	_save.disabled = not data.get("canSave",false)
	var available: Dictionary = destinations.call() if destinations.is_valid() else {}
	for id in _nav: _nav[id].disabled = not available.get(id,false)

func _request_return() -> void:
	if not _pending:
		_pending = true
		_return.text = "Confirmar regreso al menú"
		var data: Dictionary = context.call() if context.is_valid() else {}
		_message.text = data.get("warning","La sesión actual finalizará.")
		return
	if not return_title.is_valid() or not return_title.call():
		_pending = false
		_return.text = "Volver al menú principal"
		_message.text = "Regreso cancelado: no se pudo guardar el personaje. No se descartó nada."
