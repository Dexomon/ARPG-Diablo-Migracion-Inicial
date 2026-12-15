extends CanvasLayer
## A owns pause and save; this panel requests actions, never writes profiles.
const Style = preload("res://scripts/ui/obsidian/menu.gd")
var panel: PanelContainer
var resume: Callable
var save: Callable
var return_title: Callable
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

func _ready() -> void:
	layer = 12
	panel = Style.panel(self)
	var body := Style.stack(panel,"Menú de aventura","Esc · continuar","")
	_description=Style.label(body,"",Style.MUTED)
	var sections:=HBoxContainer.new()
	body.add_child(sections)
	var navigation:=Style.section(sections,"PERSONAJE Y MUNDO")
	var grid:=GridContainer.new()
	grid.columns=4
	navigation.add_child(grid)
	for entry in [["inventory","Inventario · I"],["skills","Habilidades · K"],["sheet","Ficha · F1"],["atlas","Disciplinas · L"],["paragon","Paragon · P"],["progression","Progreso · F2"],["world","Mapa · G"],["local","Mapa local · Tab"],["journal","Diario · J"],["activities","Expediciones · M"],["codex","Códice · B"],["workshop","Taller · T"],["cube","Cubo · C"]]:
		var id:String=entry[0]
		var button:=Style.button(grid,entry[1],func():
			if navigate.is_valid(): navigate.call(id))
		button.custom_minimum_size=Vector2(126,47)
		_nav[id]=button
	var contents:=Style.section(sections,"PARTIDA",false)
	contents.custom_minimum_size.x=220
	_resume=Style.button(contents,"Continuar jugando",func():
		if resume.is_valid(): resume.call())
	Style.Jade.action(_resume)
	_save=Style.button(contents,"Guardar personaje",func():
		_pending=false
		_return.text="Volver al menú principal"
		var ok:bool=save.is_valid() and save.call()
		_message.text="Personaje guardado." if ok else "No se pudo guardar. El checkpoint anterior se conserva.")
	_return=Style.button(contents,"Volver al menú principal",_request_return)
	_message=Style.label(contents,"",Style.MUTED,14)
	var config:=Settings.read()
	var options:=Style.section(body,"OPCIONES")
	var volume_text:=Style.label(options,"Volumen: %d%%"%config.volume,Style.MUTED)
	var slider:=HSlider.new()
	slider.max_value=100
	slider.step=1
	slider.value=config.volume
	options.add_child(slider)
	slider.value_changed.connect(func(v): volume_text.text="Volumen: %d%%"%int(v))
	var fullscreen:=CheckButton.new()
	fullscreen.text="Pantalla completa"
	fullscreen.button_pressed=config.fullscreen
	var control_row:=HBoxContainer.new()
	options.add_child(control_row)
	control_row.add_child(fullscreen)
	if combat_mode.is_valid():
		_combat_option=OptionButton.new()
		_combat_option.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		for mode in ["Combate clásico","Combate manual móvil","Combate automático móvil"]:_combat_option.add_item(mode)
		_combat_option.tooltip_text="F3 alterna estos modos. Manual: mantené F o clic izquierdo para atacar."
		_combat_option.select(int(combat_mode.call()))
		_combat_option.item_selected.connect(func(i:int):
			if set_combat_mode.is_valid():set_combat_mode.call(i))
		control_row.add_child(_combat_option)
	Style.button(options,"Aplicar opciones",func():
		var values:Dictionary={"volume":int(slider.value),"fullscreen":fullscreen.button_pressed}
		Settings.apply(values)
		_message.text="Opciones guardadas." if Settings.write(values) else "Opciones aplicadas; no pudieron guardarse.")
	var help := Style.section(body,"GUÍA RÁPIDA")
	Style.label(help,"WASD · mover | Shift · correr | Espacio · esquivar | F/clic · atacar al cursor | 1–6 · habilidades al cursor | Q · poción",Style.MUTED,14)
	Style.label(help,"E · hablar, recoger y entrar | I · equipo y gemas | K · cambiar habilidades en el Refugio | J · objetivo actual | Tab · mapa local | G · tránsito | H · regreso desde campos",Style.MUTED,14)
	Style.label(help,"En el Refugio, el círculo dorado del minimapa indica el siguiente edificio de campaña. Las piedras se activan acercándote y pulsando E; consultá Tab para seguir su ruta.",Style.MUTED,14)
	panel.hide()
	Style.focus_when_open(panel,_resume)

func toggle() -> void:
	if panel.visible:
		panel.hide()
		return
	_pending = false
	_return.text = "Volver al menú principal"
	_message.text = ""
	if _combat_option!=null:_combat_option.select(int(combat_mode.call()))
	var data: Dictionary = context.call() if context.is_valid() else {}
	_description.text = data.get("description","Expedición")
	_save.disabled = not data.get("canSave",false)
	var available:Dictionary=destinations.call() if destinations.is_valid() else {}
	for id in _nav: _nav[id].disabled=not available.get(id,false)
	panel.show()

func _request_return() -> void:
	if not _pending:
		_pending = true
		_return.text = "Confirmar regreso al menú"
		var data: Dictionary = context.call() if context.is_valid() else {}
		_message.text = data.get("warning","La expedición actual finalizará.")
		return
	if not return_title.is_valid() or not return_title.call():
		_pending = false
		_return.text = "Volver al menú principal"
		_message.text = "Regreso cancelado: no se pudo guardar el personaje. No se descartó nada."
