extends CanvasLayer
const Classes = preload("res://scripts/character/class_catalog.gd")
const Abilities = preload("res://scripts/abilities/catalog.gd")
var character_class := Classes.DEFAULT
var has_checkpoint: Callable
var select_character: Callable
var saving_enabled := true
var panel: PanelContainer
var options: ItemList
var details: Label
var message: Label
var confirm: Button
var _pending := ""

func _ready() -> void:
	layer = 10
	panel = PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	panel.offset_left = -480
	panel.offset_right = -12
	panel.offset_top = -295
	panel.offset_bottom = 295
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	var title := Label.new()
	title.text = "Personajes de Edran · N cerrar"
	title.add_theme_font_size_override("font_size",20)
	stack.add_child(title)
	options = ItemList.new()
	options.custom_minimum_size = Vector2(430,240)
	options.item_selected.connect(_selection)
	stack.add_child(options)
	details = Label.new()
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(details)
	confirm = Button.new()
	confirm.text = "Guardar y entrar con el personaje elegido" if saving_enabled else "Entrar sin conservar esta sesión"
	confirm.pressed.connect(_confirm)
	stack.add_child(confirm)
	message = Label.new()
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(message)
	panel.hide()
	refresh()

func refresh() -> void:
	options.clear()
	for spec in Classes.list_classes():
		var prefix := "Actual · " if spec.id == character_class else ""
		var saved: bool = has_checkpoint.call(spec.id) if has_checkpoint.is_valid() else false
		var index := options.add_item(prefix+spec.name+(" · archivo existente" if saved else " · nuevo"))
		options.set_item_metadata(index,spec.id)
		if spec.id == character_class: options.select(index)
	_pending = ""
	message.text = "Cada clase conserva su propia partida. Seleccioná otra clase y confirmá dos veces."
	_selection(options.get_selected_items()[0])

func _selection(index: int) -> void:
	_pending = ""
	var id: String = options.get_item_metadata(index)
	var spec := Classes.definition(id)
	var abilities := Abilities.for_class(id)
	details.text = "%s · atributo %s\n%s\n1: %s · 2: %s\nHabilidades de entrenamiento; modelos finales pendientes." % [
		spec.name,spec.attribute,spec.description,abilities[0].name,abilities[1].name]
	confirm.disabled = id == character_class

func _confirm() -> void:
	var chosen := options.get_selected_items()
	if chosen.size() != 1: return
	var id: String = options.get_item_metadata(chosen[0])
	if id == character_class: return
	if _pending != id:
		_pending = id
		message.text = "Confirmar %s. %s" % [Classes.definition(id).name,"Se guarda el personaje actual." if saving_enabled else "La sesión actual se descarta."]
		return
	_pending = ""
	if not select_character.is_valid() or not select_character.call(id):
		message.text = "No se pudo cambiar: se conservó el personaje actual."

func toggle() -> bool:
	panel.visible = not panel.visible
	_pending = ""
	if panel.visible: refresh()
	return panel.visible
