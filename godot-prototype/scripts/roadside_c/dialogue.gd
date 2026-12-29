extends CanvasLayer
## Campaign shell. Expeditions reuse present() in their own pause owner.
const Style = preload("res://scripts/ui/obsidian/menu.gd")
var panel: PanelContainer
var _body: VBoxContainer

func _ready() -> void:
	layer = 14
	panel = Style.panel(self)
	get_viewport().size_changed.connect(_fit_dialogue)
	_fit_dialogue()
	panel.hide()
	_body = Style.stack(panel,"Encuentros del camino","Esc · Volver al camino","")

func configure(data: Dictionary) -> void:
	for child in _body.get_children():
		_body.remove_child(child)
		child.queue_free()
	present(_body,data,panel.hide)

func _fit_dialogue() -> void:
	Style.fit_dialogue(panel)

func toggle() -> void:
	panel.visible = not panel.visible

static func present(parent: VBoxContainer, data: Dictionary, back: Callable) -> void:
	var story := Style.section(parent,data.speaker,false)
	Style.label(story,data.title,Style.ACCENT,24)
	Style.speech(story,data.text)
	if data.phase == "camp":
		var fire := Style.section(parent,"Junto al fuego · "+data.place,false)
		var reply := Style.label(fire,"",Style.GOOD,18)
		var ask := Style.button(fire,data.question,func(): reply.text = data.answer)
		Style.button(fire,"¿Qué noticias hay?",func(): reply.text = data.news)
		Style.button(fire,"¿A cuánto queda la entrada?",func():
			reply.text = "Unos %d metros por el camino más corto hasta la entrada de la zona." % data.meters)
		Style.button(fire,"Despedirse",back)
		ask.grab_focus.call_deferred()
		return
	var footer := Style.section(parent,"En el camino",false)
	var prompt: String = {"new":"Aceptar el pedido","active":"Seguir este objetivo",
		"return":"Concluir el encuentro","done":""}[data.phase]
	if data.phase in ["new","active"]:
		Style.label(footer,data.task,Style.GOOD,18)
	else:
		Style.label(footer,"Objetivo cumplido" if data.phase=="return" else "Encuentro completado",Style.GOOD,18)
	Style.label(footer,"El pedido se conserva durante esta expedición.",Style.MUTED,15)
	var focus: Button
	if not prompt.is_empty():
		var confirm: Callable = data.confirm
		focus = Style.button(footer,prompt,func():
			if confirm.is_valid(): confirm.call()
			back.call())
		Style.Jade.action(focus)
	var cancel := Style.button(footer,"Volver al camino",back)
	if focus == null: focus = cancel
	focus.grab_focus.call_deferred()
