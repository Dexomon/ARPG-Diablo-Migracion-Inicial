extends CanvasLayer
## A owns pause and save; this panel requests actions, never writes profiles.
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
var panel: PanelContainer
var resume: Callable
var save: Callable
var return_title: Callable
var context: Callable
var _resume: Button
var _save: Button
var _return: Button
var _message: Label
var _description: Label
var _pending := false

func _ready() -> void:
	layer = 12
	panel = Style.panel(self)
	var body := Style.stack(panel,"Aventura en pausa","Esc  ·  continuar","La simulación está detenida.")
	var contents := Style.section(body,"EXPEDICIÓN")
	_description = Style.label(contents)
	_resume = Style.button(contents,"Continuar jugando",func():
		if resume.is_valid(): resume.call())
	_save = Style.button(contents,"Guardar personaje",func():
		_pending = false
		_return.text = "Volver al menú principal"
		var ok: bool = save.is_valid() and save.call()
		_message.text = "Personaje guardado." if ok else "No se pudo guardar. El checkpoint anterior se conserva.")
	_return = Style.button(contents,"Volver al menú principal",_request_return)
	_message = Style.label(contents,"",Style.MUTED)
	var help := Style.section(body,"Controles")
	Style.label(help,"WASD movimiento · Espacio esquivar · F/clic ataque · 1/2 habilidades · E interactuar")
	Style.label(help,"I inventario · T taller · C Cubo · P Paragon · N personaje · M expedición · G mapa · L Atlas · H refugio",Style.MUTED)
	panel.hide()
	Style.focus_when_open(panel,_resume)

func toggle() -> void:
	if panel.visible:
		panel.hide()
		return
	_pending = false
	_return.text = "Volver al menú principal"
	_message.text = ""
	var data: Dictionary = context.call() if context.is_valid() else {}
	_description.text = data.get("description","Expedición")
	_save.disabled = not data.get("canSave",false)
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
