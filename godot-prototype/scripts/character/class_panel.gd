extends CanvasLayer
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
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
	panel = Style.panel(self)
	var stack := Style.stack(panel, "Personajes de Edran", "N · cerrar", "Elegí una clase. Cada personaje conserva su propia partida.")
	var columns := HBoxContainer.new()
	stack.add_child(columns)
	var cards := Style.section(columns, "Clases disponibles")
	options = Style.list(cards, 2, 300, 246)
	options.item_selected.connect(_selection)
	var detail := Style.section(columns, "Ficha de personaje")
	detail.custom_minimum_size.x = 340
	details = Style.label(detail, "", Style.INK, 18)
	message = Style.label(detail, "", Style.MUTED)
	confirm = Style.button(detail, _confirm_caption(), _confirm)
	panel.visibility_changed.connect(func():
		_pending = ""
		confirm.text = _confirm_caption()
	)
	Style.focus_when_open(panel, options)
	panel.hide()
	refresh()

func _confirm_caption() -> String:
	return "Guardar y entrar" if saving_enabled else "Entrar sin conservar sesión"

func refresh() -> void:
	options.clear()
	for spec in Classes.list_classes():
		var prefix := "Actual · " if spec.id == character_class else ""
		var saved: bool = has_checkpoint.call(spec.id) if has_checkpoint.is_valid() else false
		var index := options.add_item(prefix + spec.name + " · " + spec.attribute.to_upper())
		Style.decorate(options, index, spec.name + " · " + ("archivo existente" if saved else "personaje nuevo") + "\n" + spec.description, Style.CARD.lerp(Color(spec.color), 0.16))
		Style.marker(options, index, Color(spec.color))
		options.set_item_metadata(index,spec.id)
		if spec.id == character_class: options.select(index)
	_pending = ""
	message.text = "Cada clase conserva su propia partida. Seleccioná otra clase y confirmá dos veces."
	if not options.get_selected_items().is_empty(): _selection(options.get_selected_items()[0])

func _selection(index: int) -> void:
	_pending = ""
	confirm.text = _confirm_caption()
	if index < 0 or index >= options.item_count: return
	var id: String = options.get_item_metadata(index)
	var spec := Classes.definition(id)
	var abilities := Abilities.for_class(id)
	details.text = "%s · atributo %s\n\n%s\n\nHabilidades de entrenamiento\n1 — %s\n2 — %s\n\nModelos finales pendientes." % [
		spec.name,spec.attribute,spec.description,abilities[0].name,abilities[1].name]
	confirm.disabled = id == character_class
	var saved: bool = has_checkpoint.call(id) if has_checkpoint.is_valid() else false
	message.text = "Personaje actual." if confirm.disabled else ("Archivo existente. " if saved else "Personaje nuevo. ") + "Confirmá dos veces para cambiar."

func _confirm() -> void:
	var chosen := options.get_selected_items()
	if chosen.size() != 1: return
	var id: String = options.get_item_metadata(chosen[0])
	if id == character_class: return
	if _pending != id:
		_pending = id
		confirm.text = "Confirmar cambio"
		message.text = "Confirmar %s. %s" % [Classes.definition(id).name,"Se guarda el personaje actual." if saving_enabled else "La sesión actual se descarta."]
		return
	_pending = ""
	confirm.text = _confirm_caption()
	if not select_character.is_valid() or not select_character.call(id):
		message.text = "No se pudo cambiar: se conservó el personaje actual."

func toggle() -> bool:
	panel.visible = not panel.visible
	_pending = ""
	if panel.visible: refresh()
	return panel.visible
