extends CanvasLayer
const Style = preload("res://scripts/ui/hud_theme.gd")
const Catalog = preload("res://scripts/items/catalog.gd")
const SLOTS := ["arma","casco","pecho","guantes","botas","anillo","amuleto"]
const SLOT_NAMES := ["Arma","Casco","Coraza","Guantes","Botas","Anillo","Amuleto"]
var inventory
var panel: PanelContainer
# Keep the original selection metadata API for existing regression clients.
var bag_list: ItemList
var gear_list: ItemList
var message: Label
var _bag_grid: GridContainer
var _gear_grid: VBoxContainer
var _detail: Label
var _title: Label
var _equip_button: Button
var _remove_button: Button
var _selected_kind := ""
var _selected_key := ""

func _stack(parent: Control, heading: String, width: float) -> VBoxContainer:
	var stack := VBoxContainer.new()
	stack.custom_minimum_size.x = width
	stack.add_theme_constant_override("separation",6)
	parent.add_child(stack)
	stack.add_child(Style.label(heading,17,Style.BRONZE))
	return stack

func _ready() -> void:
	layer = 5
	panel = PanelContainer.new()
	panel.theme = Style.theme()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.offset_left = -505
	panel.offset_right = 505
	panel.offset_top = -286
	panel.offset_bottom = 286
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",12)
	panel.add_child(stack)
	var header := HBoxContainer.new()
	stack.add_child(header)
	_title = Style.label("INVENTARIO",24,Style.BRONZE)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title)
	var close := Button.new()
	close.text = "Cerrar  [I / Esc]"
	close.pressed.connect(func(): panel.hide())
	header.add_child(close)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation",14)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(columns)
	var gear := _stack(columns,"EQUIPADO",208)
	_gear_grid = VBoxContainer.new()
	_gear_grid.add_theme_constant_override("separation",5)
	gear.add_child(_gear_grid)
	var bag := _stack(columns,"MOCHILA",416)
	_bag_grid = GridContainer.new()
	_bag_grid.columns = 4
	_bag_grid.add_theme_constant_override("h_separation",5)
	_bag_grid.add_theme_constant_override("v_separation",5)
	bag.add_child(_bag_grid)
	var detail := _stack(columns,"INSPECCIÓN",300)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(285,340)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	detail.add_child(scroll)
	_detail = Style.label("Seleccioná una pieza para ver sus atributos.",15)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_detail)
	_equip_button = Button.new()
	_equip_button.text = "Equipar"
	_equip_button.custom_minimum_size.y = 40
	_equip_button.pressed.connect(_equip)
	detail.add_child(_equip_button)
	_remove_button = Button.new()
	_remove_button.text = "Desequipar"
	_remove_button.custom_minimum_size.y = 40
	_remove_button.pressed.connect(_unequip)
	detail.add_child(_remove_button)
	message = Style.label("Juego pausado mientras el menú está abierto.",14,Style.MUTED)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(message)
	bag_list = ItemList.new()
	gear_list = ItemList.new()
	panel.add_child(bag_list)
	panel.add_child(gear_list)
	bag_list.hide()
	gear_list.hide()
	panel.hide()
	inventory.changed.connect(refresh)
	refresh()

func _rarity(item: Dictionary) -> Color:
	var rarity := str(item.get("displayRarity","")).to_lower()
	if "primordial" in rarity: return Color("#efaaa5")
	if "mítico" in rarity: return Color("#eea6cf")
	if "legend" in rarity: return Color("#e5b677")
	if "épico" in rarity: return Color("#bfa4ec")
	if "poco común" in rarity: return Color("#9ebcee")
	if "set" in rarity or "conjunto" in rarity: return Color("#83cca2")
	if "raro" in rarity: return Color("#e7d48c")
	if "mágic" in rarity or "magic" in rarity: return Color("#9ebcee")
	return Style.TEXT

func _name(item: Dictionary) -> String:
	return str(item.get("name",Catalog.base(str(item.get("base_id",""))).get("name","Pieza")))

func _tile(text: String, item: Dictionary, kind: String, key: String, dimensions: Vector2) -> Button:
	var tile := Button.new()
	tile.text = text
	tile.custom_minimum_size = dimensions
	tile.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	tile.clip_text = true
	tile.disabled = item.is_empty()
	if not item.is_empty():
		tile.add_theme_color_override("font_color",_rarity(item))
		tile.tooltip_text = inventory.label_for(item)
		tile.pressed.connect(_select.bind(kind,key))
		if _selected_kind == kind and _selected_key == key:
			tile.add_theme_stylebox_override("normal",Style.frame(Style.PANEL,Style.BRONZE,6))
	return tile

func refresh() -> void:
	if bag_list == null: return
	bag_list.clear()
	gear_list.clear()
	for container in [_bag_grid,_gear_grid]:
		for child in container.get_children():
			container.remove_child(child)
			child.queue_free()
	var bag: Array = inventory.bag()
	var equipment: Dictionary = inventory.equipment()
	_title.text = "INVENTARIO   ·   %d / %d" % [bag.size(),inventory.capacity]
	for i in range(SLOTS.size()):
		var slot: String = SLOTS[i]
		var item: Dictionary = equipment.get(slot,{})
		var tile := _tile(SLOT_NAMES[i] + "\n" + (_name(item) if not item.is_empty() else "Vacío"),item,"gear",slot,Vector2(208,48))
		_gear_grid.add_child(tile)
		if not item.is_empty():
			var index := gear_list.add_item(slot+": "+inventory.label_for(item))
			gear_list.set_item_metadata(index,slot)
			gear_list.set_item_tooltip(index,inventory.details_for(item))
			if _selected_kind == "gear" and _selected_key == slot: gear_list.select(index)
	for i in range(inventory.capacity):
		var item: Dictionary = bag[i] if i < bag.size() else {}
		var id := str(item.get("id",""))
		var tile := _tile(_name(item) if not item.is_empty() else "—",item,"bag",id,Vector2(101,58))
		_bag_grid.add_child(tile)
		if not item.is_empty():
			var index := bag_list.add_item(inventory.label_for(item))
			bag_list.set_item_metadata(index,id)
			bag_list.set_item_tooltip(index,inventory.details_for(item))
			if _selected_kind == "bag" and _selected_key == id: bag_list.select(index)
	_show_detail()

func _select(kind: String, key: String) -> void:
	_selected_kind = kind
	_selected_key = key
	refresh()

func _show_detail() -> void:
	var item: Dictionary = {}
	if _selected_kind == "gear":
		item = inventory.equipment().get(_selected_key,{})
	elif _selected_kind == "bag":
		for candidate in inventory.bag():
			if candidate.id == _selected_key:
				item = candidate
				break
	_equip_button.disabled = item.is_empty() or _selected_kind != "bag"
	_remove_button.disabled = item.is_empty() or _selected_kind != "gear"
	_detail.text = "Seleccioná una pieza para ver nivel, rareza y atributos." if item.is_empty() else inventory.details_for(item)
	if item.is_empty():
		_selected_kind = ""
		_selected_key = ""

func toggle() -> bool:
	panel.visible = not panel.visible
	if panel.visible: refresh()
	return panel.visible

func _equip() -> void:
	var chosen := bag_list.get_selected_items()
	if chosen.size() > 0:
		var id: String = bag_list.get_item_metadata(chosen[0])
		message.text = "Equipado · estadísticas actualizadas." if inventory.equip(id) else "No compatible o nivel insuficiente."

func _unequip() -> void:
	var chosen := gear_list.get_selected_items()
	if chosen.size() > 0:
		var slot: String = gear_list.get_item_metadata(chosen[0])
		message.text = "Desequipado." if inventory.unequip(slot) else "Mochila llena."
