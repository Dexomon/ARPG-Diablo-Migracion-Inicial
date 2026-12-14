extends CanvasLayer
const Obsidian = preload("res://scripts/ui/obsidian/skin.gd")
## Read-only provider; all changes require explicit confirmation against a fresh snapshot.
var panel := PanelContainer.new()
var body := VBoxContainer.new()
var rows := VBoxContainer.new()
var scroll := ScrollContainer.new()
var detail := Label.new()
var confirm := Button.new()
var cancel := Button.new()
var heading := Label.new()
var controls := HBoxContainer.new()
var provider: Callable
var action: Callable
var data := {}
var pending := {}
var sent := {}
var busy := false
var owner_id := ""

func _ready() -> void:
	add_child(panel)
	Obsidian.mount(panel,16,true)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = 24
	panel.offset_right = -24
	panel.offset_top = 16
	panel.offset_bottom = -16
	panel.add_child(body)
	body.add_child(heading)
	Obsidian.heading(heading,27)
	heading.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_child(controls)
	body.add_child(scroll)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.follow_focus = true
	scroll.add_child(rows)
	rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.add_child(detail)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var footer := HBoxContainer.new()
	body.add_child(footer)
	footer.add_child(confirm)
	Obsidian.action(confirm)
	footer.add_child(cancel)
	confirm.text = "Confirmar"
	cancel.text = "Cancelar"
	confirm.pressed.connect(submit)
	cancel.pressed.connect(clear_selection)
	var close := Button.new()
	close.text = "Cerrar"
	footer.add_child(close)
	Obsidian.close(close)
	close.pressed.connect(toggle)
	setup()
	panel.hide()
	clear_selection()

func setup() -> void:
	pass

func configure(p: Callable, a: Callable) -> void:
	provider = p
	action = a
	owner_id = ""
	sent.clear()
	refresh()

func read_provider() -> Dictionary:
	var v: Variant = provider.call() if provider.is_valid() else null
	if not v is Dictionary or not v.get("characterId") is String or v.characterId.strip_edges().is_empty() or not v.get("revision") is int or v.revision < 0:
		return {}
	if owner_id != "" and owner_id != v.characterId:
		return {}
	if not valid_model(v):
		return {}
	owner_id = v.characterId
	return v.duplicate(true)

func valid_model(_v: Dictionary) -> bool:
	return false

func toggle() -> void:
	panel.visible = not panel.visible
	refresh()
	if panel.visible:
		cancel.grab_focus()

func clear_selection() -> void:
	pending = {}
	confirm.disabled = true
	detail.text = ""

func refresh() -> void:
	clear_selection()
	data = read_provider()
	rebuild()

func rebuild() -> void:
	for child in rows.get_children():
		rows.remove_child(child)
		child.queue_free()
	if data.is_empty():
		detail.text = "Datos del personaje no disponibles."
	else:
		draw_rows()

func draw_rows() -> void:
	pass

func choose(intent: Dictionary, description: String) -> void:
	pending = intent.duplicate(true)
	detail.text = description
	confirm.disabled = pending.is_empty() or sent == {"id":owner_id,"revision":data.revision}

func confirmation_valid(current: Dictionary) -> bool:
	return current == data

func submit() -> void:
	if busy or pending.is_empty() or confirm.disabled or not panel.visible:
		return
	var current := read_provider()
	if current.is_empty() or not confirmation_valid(current) or not action.is_valid():
		refresh()
		detail.text = "La vista cambió. Volvé a seleccionar."
		return
	busy = true
	var token := {"id":owner_id,"revision":data.revision}
	var intent := pending.duplicate(true)
	clear_selection()
	var accepted: Variant = action.call(intent)
	if is_same(accepted,true):
		sent = token
	refresh()
	detail.text = "Solicitud aceptada." if is_same(accepted,true) else "Solicitud rechazada."
	busy = false

func button(parent: Control, label: String, callback: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.pressed.connect(callback)
	parent.add_child(b)
	return b
