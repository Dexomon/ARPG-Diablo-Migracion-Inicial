extends CanvasLayer
const Style = preload("res://scripts/ui/hud_theme.gd")
const Catalog = preload("res://scripts/items/catalog.gd")
const Filters=preload("res://scripts/stash_core/filter_rules.gd")
const Symbols = preload("res://scripts/ui/item_symbols.gd")
var _symbols = Symbols.new()
const SLOTS := ["arma","casco","pecho","guantes","botas","anillo","amuleto"]
const SLOT_NAMES := ["Arma","Casco","Coraza","Guantes","Botas","Anillo","Amuleto"]
var inventory
var compare_provider: Callable
var inspect_selected: Callable
var _inspect_button: Button
var _comparison: VBoxContainer
var _compare_hint: Label
var panel: PanelContainer
# Keep the original selection metadata API for existing regression clients.
var bag_list: ItemList
var gear_list: ItemList
var message: Label
var _bag_grid: GridContainer
var _gear_grid: GridContainer
var _capacity: Label
var _item_name: Label
var _detail: Label
var _title: Label
var _equip_button: Button
var _remove_button: Button
var _selected_kind := ""
var _selected_key := ""
var _filter:=Filters.default_filter()
var _filter_rarity:OptionButton
var _filter_slot:OptionButton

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
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",8)
	panel.add_child(stack)
	var header := HBoxContainer.new()
	stack.add_child(header)
	_title = Style.label("INVENTARIO",24,Style.BRONZE)
	_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_title)
	_filter_rarity=OptionButton.new()
	_filter_rarity.add_item("Rareza: todas")
	for rarity in Filters.RARITIES.slice(1): _filter_rarity.add_item(rarity.capitalize()+" o superior")
	_filter_rarity.item_selected.connect(func(index):
		_filter.minRarity=Filters.RARITIES[index]
		_selected_kind=""
		_selected_key=""
		refresh())
	header.add_child(_filter_rarity)
	_filter_slot=OptionButton.new()
	_filter_slot.add_item("Tipo: todos")
	for slot in SLOT_NAMES: _filter_slot.add_item(slot)
	_filter_slot.item_selected.connect(func(index):
		_filter.slots=SLOTS.duplicate() if index==0 else [SLOTS[index-1]]
		_selected_kind=""
		_selected_key=""
		refresh())
	header.add_child(_filter_slot)
	_filter_rarity.visible=inventory.mode()=="loot2"
	_filter_slot.visible=inventory.mode()=="loot2"
	var close := Button.new()
	close.text = "Cerrar · Esc"
	close.pressed.connect(func(): panel.hide())
	header.add_child(close)
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation",12)
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(columns)
	var gear := _stack(columns,"EQUIPADO",174)
	_gear_grid = GridContainer.new()
	_gear_grid.columns = 2
	_gear_grid.add_theme_constant_override("h_separation",5)
	_gear_grid.add_theme_constant_override("v_separation",5)
	gear.add_child(_gear_grid)
	var bag := _stack(columns,"MOCHILA",335)
	_capacity=Style.label("",13,Style.MUTED)
	bag.add_child(_capacity)
	_bag_grid = GridContainer.new()
	_bag_grid.columns = 6
	_bag_grid.add_theme_constant_override("h_separation",5)
	_bag_grid.add_theme_constant_override("v_separation",5)
	bag.add_child(_bag_grid)
	var detail := _stack(columns,"PIEZA SELECCIONADA",250)
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0,80)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_item_name=Style.label("Elegí una pieza",19,Style.BRONZE)
	_item_name.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail.add_child(_item_name)
	detail.add_child(scroll)
	_detail = Style.label("Seleccioná una pieza para ver sus atributos.",15)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var details_stack := VBoxContainer.new()
	details_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(details_stack)
	_comparison = VBoxContainer.new()
	_comparison.add_theme_constant_override("separation",4)
	details_stack.add_child(_comparison)
	_compare_hint = Style.label("",12,Style.MUTED)
	_compare_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details_stack.add_child(_compare_hint)
	details_stack.add_child(HSeparator.new())
	details_stack.add_child(_detail)
	_equip_button = Button.new()
	_equip_button.text = "Equipar"
	_equip_button.custom_minimum_size.y = 40
	_equip_button.pressed.connect(_equip)
	detail.add_child(_equip_button)
	_inspect_button = Button.new()
	_inspect_button.text = "Comparación detallada"
	_inspect_button.custom_minimum_size.y = 36
	_inspect_button.visible = inspect_selected.is_valid()
	_inspect_button.pressed.connect(func():
		if _selected_kind == "bag" and inspect_selected.is_valid(): inspect_selected.call(_selected_key))
	detail.add_child(_inspect_button)
	_remove_button = Button.new()
	_remove_button.text = "Desequipar"
	_remove_button.custom_minimum_size.y = 40
	_remove_button.pressed.connect(_unequip)
	detail.add_child(_remove_button)
	message = Style.label("Elegí una pieza · pasá el cursor para ver su nombre.",13,Style.MUTED)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(message)
	bag_list = ItemList.new()
	gear_list = ItemList.new()
	panel.add_child(bag_list)
	panel.add_child(gear_list)
	bag_list.hide()
	gear_list.hide()
	get_viewport().size_changed.connect(_fit)
	_fit()
	panel.hide()
	inventory.changed.connect(refresh)
	refresh()

func _fit() -> void:
	Style.fit_centered(panel,Vector2(1070,570))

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
	var base_id := str(item.get("baseId",item.get("base_id","")))
	var slot := str(item.get("slot",Catalog.base(base_id).get("slot",key if kind=="gear" else "")))
	tile.icon = _symbols.icon(slot,base_id)
	tile.add_theme_constant_override("icon_max_width",32)
	tile.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if kind=="gear": tile.vertical_icon_alignment=VERTICAL_ALIGNMENT_TOP
	elif item.is_empty(): tile.icon=null
	if item.is_empty(): tile.tooltip_text="Ranura vacía"
	if not item.is_empty():
		var rarity := _rarity(item)
		tile.add_theme_color_override("font_color",rarity)
		tile.add_theme_stylebox_override("normal",Style.frame(Style.INK,rarity.darkened(.1),3))
		tile.tooltip_text = inventory.label_for(item)
		tile.pressed.connect(_select.bind(kind,key))
		if _selected_kind == kind and _selected_key == key:
			tile.add_theme_stylebox_override("normal",Style.frame(Style.PANEL,Style.BRONZE,3))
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
	var total:int=bag.size()
	if inventory.mode()=="loot2": bag=bag.filter(func(item): return Filters.matches(item,_filter))
	_capacity.text = "%d / %d espacios" % [total,inventory.capacity]
	if bag.size()!=total: _capacity.text+=" · %d visibles"%bag.size()
	if _selected_kind=="bag" and not bag.any(func(item):return item.id==_selected_key):
		_selected_kind=""
		_selected_key=""
	for i in range(SLOTS.size()):
		var slot: String = SLOTS[i]
		var item: Dictionary = equipment.get(slot,{})
		var tile := _tile(SLOT_NAMES[i],item,"gear",slot,Vector2(83,67))
		_gear_grid.add_child(tile)
		if not item.is_empty():
			var index := gear_list.add_item(slot+": "+inventory.label_for(item))
			gear_list.set_item_metadata(index,slot)
			gear_list.set_item_tooltip(index,inventory.details_for(item))
			if _selected_kind == "gear" and _selected_key == slot: gear_list.select(index)
	for i in range(inventory.capacity):
		var item: Dictionary = bag[i] if i < bag.size() else {}
		var id := str(item.get("id",""))
		var tile := _tile("",item,"bag",id,Vector2(52,57))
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
	_equip_button.visible = _selected_kind != "gear"
	_remove_button.disabled = item.is_empty() or _selected_kind != "gear"
	_remove_button.visible = _selected_kind == "gear"
	_inspect_button.disabled = item.is_empty() or _selected_kind != "bag"
	_inspect_button.visible = inspect_selected.is_valid() and _selected_kind == "bag"
	_show_comparison(item)
	_item_name.text = "Elegí una pieza" if item.is_empty() else _name(item)
	_item_name.add_theme_color_override("font_color",Style.BRONZE if item.is_empty() else _rarity(item))
	_detail.text = "Seleccioná un objeto de la mochila o del equipo." if item.is_empty() else inventory.details_for(item).trim_prefix(_name(item)+"\n")
	if item.is_empty():
		_selected_kind = ""
		_selected_key = ""

func _show_comparison(item: Dictionary) -> void:
	for node in _comparison.get_children():
		_comparison.remove_child(node)
		node.queue_free()
	_compare_hint.text = ""
	if item.is_empty() or _selected_kind != "bag" or not compare_provider.is_valid(): return
	var result: Dictionary = compare_provider.call(str(item.id))
	_comparison.add_child(Style.label("CAMBIO AL EQUIPAR",14,Style.BRONZE))
	if not result.get("available",false):
		_compare_hint.text = result.get("reason","Comparación no disponible")
		return
	var equipment: Dictionary = inventory.equipment()
	var previous: Dictionary = equipment.get(item.get("slot",""),{})
	_compare_hint.text = "Reemplaza: "+_name(previous) if not previous.is_empty() else "Ranura vacía"
	_compare_hint.tooltip_text = "Comparación sin efectos temporales"
	for metric in result.metrics:
		var delta: float = metric.new-metric.old
		var color := Color("#77c9a0") if delta > 0.00001 else (Color("#e39a90") if delta < -0.00001 else Style.MUTED)
		var change := "↑ " if delta > 0.00001 else ("↓ " if delta < -0.00001 else "= ")
		var formatted := "%+.1f%%" % (delta/metric.old*100.0) if absf(metric.old) > 0.00001 else "%+.2f" % delta
		var row := Style.label("%s   %s%s" % [metric.name,change,formatted],14,color)
		row.tooltip_text = "%.2f → %.2f" % [metric.old,metric.new]
		_comparison.add_child(row)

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
