extends CanvasLayer
const Item = preload("res://scripts/items/item.gd")
var inventory
var panel: PanelContainer
var bag_list: ItemList
var gear_list: ItemList
var message: Label

func _ready() -> void:
	layer = 5
	panel = PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	panel.offset_left = -390
	panel.offset_right = -16
	panel.offset_top = -260
	panel.offset_bottom = 260
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	panel.add_child(stack)
	var title := Label.new()
	title.text = "Inventario · Loot 2.0" if inventory.mode() == "loot2" else "Inventario · Edran (experimental)"
	title.add_theme_font_size_override("font_size", 19)
	stack.add_child(title)
	bag_list = ItemList.new()
	bag_list.custom_minimum_size = Vector2(340, 180)
	stack.add_child(bag_list)
	var equip := Button.new()
	equip.text = "Equipar selección"
	equip.pressed.connect(_equip)
	stack.add_child(equip)
	gear_list = ItemList.new()
	gear_list.custom_minimum_size = Vector2(340, 120)
	stack.add_child(gear_list)
	var remove := Button.new()
	remove.text = "Desequipar selección"
	remove.pressed.connect(_unequip)
	stack.add_child(remove)
	message = Label.new()
	message.text = "I: cerrar · El combate no se pausa"
	stack.add_child(message)
	panel.hide()
	inventory.changed.connect(refresh)
	refresh()

func refresh() -> void:
	if bag_list == null:
		return
	bag_list.clear()
	for item in inventory.bag():
		var index := bag_list.add_item(inventory.label_for(item))
		bag_list.set_item_metadata(index, item.id)
		bag_list.set_item_tooltip(index, inventory.details_for(item))
	gear_list.clear()
	var equipment: Dictionary = inventory.equipment()
	for slot in equipment:
		var index := gear_list.add_item(slot + ": " + inventory.label_for(equipment[slot]))
		gear_list.set_item_metadata(index, slot)
		gear_list.set_item_tooltip(index, inventory.details_for(equipment[slot]))

func toggle() -> bool:
	panel.visible = not panel.visible
	return panel.visible

func _equip() -> void:
	var chosen := bag_list.get_selected_items()
	if chosen.size() > 0:
		var id: String = bag_list.get_item_metadata(chosen[0])
		message.text = "Equipado · vista de estadísticas actualizada" if inventory.equip(id) else "No compatible o nivel insuficiente."

func _unequip() -> void:
	var chosen := gear_list.get_selected_items()
	if chosen.size() > 0:
		var slot: String = gear_list.get_item_metadata(chosen[0])
		message.text = "Desequipado" if inventory.unequip(slot) else "Mochila llena."
