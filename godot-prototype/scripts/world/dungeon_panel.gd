extends CanvasLayer
const Catalog = preload("res://scripts/dungeons/dungeon_catalog.gd")
var panel: PanelContainer
var options: ItemList
var button: Button
var info: Label
var prepare: Callable
var leave: Callable
var active_id := ""
var level := 1
var difficulty := 0
var _pending := ""

func _ready() -> void:
	layer = 10
	panel = PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	panel.offset_left = -465
	panel.offset_right = -10
	panel.offset_top = -200
	panel.offset_bottom = 200
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	var title := Label.new()
	title.text = "Expediciones de Edran · M cerrar"
	stack.add_child(title)
	options = ItemList.new()
	options.custom_minimum_size = Vector2(420,150)
	options.item_selected.connect(func(_index): _pending = ""; refresh_info())
	stack.add_child(options)
	info = Label.new()
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(info)
	button = Button.new()
	button.pressed.connect(confirm)
	stack.add_child(button)
	panel.hide()

func configure(player_level: int, next_difficulty: int, current_id: String) -> void:
	level = player_level
	difficulty = next_difficulty
	active_id = current_id
	_pending = ""
	options.clear()
	for choice in Catalog.list_activities():
		var index := options.add_item("%s · Nv. %d" % [choice.name,choice.minLevel])
		options.set_item_metadata(index,choice.id)
		options.set_item_disabled(index,level < choice.minLevel or not active_id.is_empty())
	if active_id.is_empty():
		for i in range(options.item_count):
			if not options.is_item_disabled(i):
				options.select(i)
				break
	refresh_info()

func refresh_info() -> void:
	if not active_id.is_empty():
		info.text = "Expedición activa. Abandonar vuelve a la arena, conserva lo recogido y no entrega premio de finalización."
		button.text = "Abandonar expedición"
		button.disabled = false
		return
	button.text = "Entrar en mazmorra"
	var chosen := options.get_selected_items()
	button.disabled = chosen.is_empty()
	if chosen.is_empty():
		info.text = "No hay expediciones disponibles."
		return
	var activity := Catalog.get_activity(options.get_item_metadata(chosen[0]))
	info.text = "%d salas · dificultad próxima %d\nSe descarta el escenario actual y el botín que no recogiste. Conservás tu personaje y equipo." % [activity.roomCount,difficulty+1]

func confirm() -> void:
	var chosen := options.get_selected_items()
	var action := "leave" if not active_id.is_empty() else (str(options.get_item_metadata(chosen[0])) if not chosen.is_empty() else "")
	if action.is_empty(): return
	if _pending != action:
		_pending = action
		info.text = "Confirmá otra vez para %s." % ("abandonar" if action == "leave" else "entrar")
		return
	_pending = ""
	var ok: bool = leave.call() if action == "leave" and leave.is_valid() else (prepare.call(action) if prepare.is_valid() else false)
	if not ok: info.text = "No se pudo cambiar de expedición. Se conservó el estado actual."

func toggle() -> bool:
	panel.visible = not panel.visible
	_pending = ""
	return panel.visible
