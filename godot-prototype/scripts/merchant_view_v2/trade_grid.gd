extends ScrollContainer
## Presentation only. Each occupied well maps to one offer in one revision.
const Layout = preload("res://scripts/ui/obsidian/inventory_layout.gd")
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const TINT := {"poco común":"9ebcee","épico":"bfa4ec","legendario":"e5b677","mítico":"eea6cf"}
signal item_selected(index: int)
signal quick_sale(offer_id: String, revision: int)
var item_count := 0
var wells := GridContainer.new()
var _revision := -1
var displayed_revision: int:
	get: return _revision
var _bag := false
var _selected := -1
var _target: Callable
var _accept: Callable

func _ready() -> void:
	horizontal_scroll_mode = SCROLL_MODE_DISABLED
	size_flags_horizontal = SIZE_EXPAND_FILL
	size_flags_vertical = SIZE_EXPAND_FILL
	custom_minimum_size.y = 80
	follow_focus = true
	wells.columns = Layout.COLUMNS
	wells.add_theme_constant_override("h_separation",2)
	wells.add_theme_constant_override("v_separation",2)
	wells.size_flags_horizontal = SIZE_EXPAND_FILL
	add_child(wells)
	resized.connect(_fit)
	_fit()

func _fit() -> void:
	var available := maxi(1,int(size.x)-22)
	wells.columns = clampi(floori((available+2)/34.0),1,Layout.COLUMNS)
	var side := mini(64,floori((available+2.0)/wells.columns)-2)
	for tile in wells.get_children():
		tile.custom_minimum_size = Vector2(0,maxi(32,side))

func receive_sales(can_sell: Callable, sell: Callable) -> void:
	_accept = can_sell
	_target = sell
	for area in [self,wells]:
		area.set_drag_forwarding(Callable(),_accept,_target)

func reset(revision: int, bag: bool) -> void:
	_revision = revision
	_bag = bag
	_selected = -1
	item_count = 0
	for tile in wells.get_children():
		wells.remove_child(tile)
		tile.queue_free()

func _tile() -> Button:
	var tile := Button.new()
	tile.size_flags_horizontal = SIZE_EXPAND_FILL
	tile.mouse_default_cursor_shape = CURSOR_POINTING_HAND
	tile.texture_filter = TEXTURE_FILTER_LINEAR
	wells.add_child(tile)
	if not _bag:
		tile.set_drag_forwarding(Callable(),_accept,_target)
	return tile

func append_offer(row: Dictionary, icon: Texture2D, currency: String) -> void:
	var tile := _tile()
	tile.icon = icon
	tile.set_meta("offer",row.id)
	tile.set_meta("tint",Color(TINT.get(row.get("rarity",""),"938762")))
	tile.tooltip_text = "%s · %d %s\n%s" % [row.name,row.price,currency,row.get("description","")]
	if row.protected:
		tile.tooltip_text += "\nProtegido"
		var mark := Label.new()
		mark.text = "◆"
		mark.mouse_filter = MOUSE_FILTER_IGNORE
		mark.add_theme_color_override("font_color",Style.ACCENT)
		mark.add_theme_constant_override("outline_size",4)
		tile.add_child(mark)
	elif _bag:
		tile.tooltip_text += "\nShift + clic izquierdo o arrastrá para vender"
		tile.set_drag_forwarding(_drag.bind(tile,_revision),Callable(),Callable())
	Layout.style_slot(tile,false,tile.get_meta("tint"),false)
	tile.pressed.connect(_choose.bind(item_count,_revision))
	if _bag:
		tile.gui_input.connect(_shortcut.bind(tile,row.id,_revision))
	item_count += 1

func pad(capacity: int) -> void:
	for i in range(item_count,capacity):
		var tile := _tile()
		tile.disabled = true
		tile.mouse_default_cursor_shape = CURSOR_ARROW
		tile.focus_mode = FOCUS_NONE
		Layout.style_slot(tile,false,Style.BORDER,false)
	_fit()

func _drag(_where: Vector2, tile: Button, revision: int) -> Variant:
	if revision != _revision: return null
	var ghost := TextureRect.new()
	ghost.texture = tile.icon
	ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ghost.size = Vector2(48,48)
	ghost.mouse_filter = MOUSE_FILTER_IGNORE
	tile.set_drag_preview(ghost)
	return {"bag":get_instance_id(),"revision":revision,"offer":tile.get_meta("offer")}

func _choose(index: int, revision: int) -> void:
	if revision != _revision: return
	item_selected.emit(index)

func _shortcut(event: InputEvent, tile: Button, id: String, revision: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.shift_pressed and event.pressed:
		tile.accept_event()
		quick_sale.emit(id,revision)

func get_item_metadata(index: int) -> String:
	return wells.get_child(index).get_meta("offer")

func get_item_icon(index: int) -> Texture2D:
	return wells.get_child(index).icon

func select(index: int) -> void:
	deselect_all()
	_selected = index
	var tile := wells.get_child(index) as Button
	Layout.style_slot(tile,false,tile.get_meta("tint"),true)

func deselect_all() -> void:
	if _selected < 0: return
	var tile := wells.get_child(_selected) as Button
	Layout.style_slot(tile,false,tile.get_meta("tint"),false)
	if tile.draw.is_connected(Style.Jade._corners.bind(tile)):
		tile.draw.disconnect(Style.Jade._corners.bind(tile))
	_selected = -1
