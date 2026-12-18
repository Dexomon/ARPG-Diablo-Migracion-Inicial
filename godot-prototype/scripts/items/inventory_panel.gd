extends CanvasLayer
const CompareReadout = preload("res://scripts/presentation_v2/gear_compare_accessibility/comparison_readout.gd")
const CompareRows = preload("res://scripts/presentation_v2/gear_compare_accessibility/comparison_rows.gd")
const Style = preload("res://scripts/ui/obsidian/compact.gd")
const Layout = preload("res://scripts/ui/obsidian/inventory_layout.gd")
var _layout := Layout.new()
const Catalog = preload("res://scripts/items/catalog.gd")
const Filters=preload("res://scripts/stash_core/filter_rules.gd")
const Symbols = preload("res://scripts/ui/obsidian/gear_art.gd")
var _symbols = Symbols.new()
const SLOTS := ["arma","casco","pecho","guantes","botas","anillo","amuleto"]
const SLOT_NAMES := ["Arma","Casco","Coraza","Guantes","Botas","Anillo","Amuleto"]
var inventory
var workshop
var open_gem:Callable
var open_alternate:Callable
var _gem_grid: HBoxContainer
var _gem_count: Label
var _socket_rows:Dictionary={}
var _comparison_cache:Dictionary={}
var _loose_gems:Dictionary={}
var _socket_detail:HBoxContainer
var _stats_summary:Label
var _alternate_button:Button
var _gear_scroll:ScrollContainer
var _bag_scroll:ScrollContainer
var compare_provider: Callable
var identity_provider: Callable
const ArsenalView = preload("res://scripts/expeditions_c/arsenal.gd")
const WeaponPreview = preload("res://scripts/expeditions_c/weapon_preview.gd")
var _weapon_preview := WeaponPreview.new()
var _item_art:TextureRect
var inspect_selected: Callable
var _comparison: VBoxContainer
var _comparison_rows: CompareRows
var _compare_hint: Label
var panel: PanelContainer
# Keep the original selection metadata API for existing regression clients.
var bag_list: ItemList
var gear_list: ItemList
var message: Label
var _bag_grid: GridContainer
var _gear_grid: Control
var _capacity: Label
var _search:LineEdit
var _sort:OptionButton
var _item_name: Label
var _detail: Label
var _title: Label
var _equip_button: Button
var _remove_button: Button
var _favorite_button: Button
var _drop_button:Button
var _drop_pending: String=""
var drop_provider:Callable
var _selected_kind := ""
var _selected_key := ""
var _filter:=Filters.default_filter()
var _filter_rarity:OptionButton
var _filter_slot:OptionButton

func _ready() -> void:
	layer = 5
	panel = PanelContainer.new()
	add_child(panel)
	_layout.build(panel)
	_layout.dismiss.pressed.connect(_dismiss_detail)
	var page := _layout.page
	_title = Style.label("Inventario",24,Style.BRONZE)
	Style.Jade.heading(_title,34)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Layout.place(page,_title,[182,13,236,42])
	if open_alternate.is_valid():
		_alternate_button = Button.new()
		_alternate_button.text = "Compacta"
		_alternate_button.tooltip_text = "Abrir la vista compacta"
		_alternate_button.pressed.connect(func():open_alternate.call())
		Layout.place(page,_alternate_button,[22,17,111,38])
	var close := Button.new()
	close.text = "Cerrar · Esc"
	Style.Jade.close(close)
	close.pressed.connect(panel.hide)
	Layout.place(page,close,[468,17,110,38])

	_gear_scroll = ScrollContainer.new()
	_gear_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_gear_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	Layout.place(page,_gear_scroll,Layout.GEAR)
	_gear_grid = Control.new()
	_gear_grid.custom_minimum_size = Vector2(Layout.GEAR[2],Layout.GEAR[3])
	_gear_scroll.add_child(_gear_grid)
	_stats_summary = Style.label("",14,Style.BRONZE)
	_stats_summary.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	Layout.place(page,_stats_summary,[245,355,110,24])

	var tools_row := HBoxContainer.new()
	Layout.place(page,tools_row,[19,448,562,40])
	_search = LineEdit.new()
	_search.placeholder_text = "Buscar"
	_search.max_length = 80
	_search.clear_button_enabled = true
	_search.text_changed.connect(func(_value): refresh())
	_search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_search.size_flags_stretch_ratio = 1.35
	tools_row.add_child(_search)
	_filter_rarity=OptionButton.new()
	_filter_rarity.add_item("Rareza")
	for rarity in Filters.RARITIES.slice(1): _filter_rarity.add_item(rarity.capitalize()+" +")
	_filter_rarity.item_selected.connect(func(index):
		_filter.minRarity=Filters.RARITIES[index]
		_selected_kind=""
		_selected_key=""
		_layout.inspect(false)
		refresh())
	_filter_rarity.tooltip_text = "Rareza mínima"
	_filter_slot=OptionButton.new()
	_filter_slot.add_item("Ranura")
	for slot in SLOT_NAMES: _filter_slot.add_item(slot)
	_filter_slot.item_selected.connect(func(index):
		_filter.slots=SLOTS.duplicate() if index==0 else [SLOTS[index-1]]
		_selected_kind=""
		_selected_key=""
		_layout.inspect(false)
		refresh())
	_filter_slot.tooltip_text = "Filtrar por ranura"
	_filter_rarity.visible=inventory.mode()=="loot2"
	_filter_slot.visible=inventory.mode()=="loot2"
	_sort = OptionButton.new()
	for name_ in ["Orden","Rareza","Nombre","Tipo"]: _sort.add_item(name_)
	_sort.tooltip_text = "Orden de la mochila"
	_sort.item_selected.connect(func(_index): refresh())
	for dropdown in [_filter_rarity,_filter_slot,_sort]:
		dropdown.clip_text = true
		dropdown.fit_to_longest_item = false
		dropdown.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tools_row.add_child(dropdown)
	_bag_grid = GridContainer.new()
	_bag_grid.columns = Layout.COLUMNS
	_bag_grid.add_theme_constant_override("h_separation",Layout.GAP)
	_bag_grid.add_theme_constant_override("v_separation",Layout.GAP)
	_bag_scroll = ScrollContainer.new()
	_bag_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_bag_scroll.follow_focus = true
	Layout.place(page,_bag_scroll,Layout.BAG)
	_bag_scroll.add_child(_bag_grid)
	_capacity = Style.label("",16,Style.MUTED)
	_capacity.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_capacity.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	Layout.place(page,_capacity,[268,750,311,32])
	if workshop!=null and open_gem.is_valid():
		_gem_count = Style.label("Gemas",15,Style.BRONZE)
		_gem_count.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Layout.place(page,_gem_count,[27,389,102,48])
		var gem_scroll := ScrollContainer.new()
		gem_scroll.follow_focus = true
		gem_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		Layout.place(page,gem_scroll,[130,388,446,54])
		_gem_grid = HBoxContainer.new()
		_gem_grid.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		gem_scroll.add_child(_gem_grid)
	else:
		var help := Style.label("Elegí una pieza para inspeccionarla",16,Style.MUTED)
		help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		help.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		Layout.place(page,help,[24,390,552,46])

	var detail := _layout.details
	detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var preview_row:=HBoxContainer.new()
	detail.add_child(preview_row)
	_item_art=TextureRect.new()
	_item_art.custom_minimum_size=Vector2(64,64)
	_item_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_item_art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_item_art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	preview_row.add_child(_weapon_preview)
	preview_row.add_child(_item_art)
	_item_art.hide()
	_item_name=Style.label("Elegí una pieza",19,Style.BRONZE)
	_item_name.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_item_name.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	preview_row.add_child(_item_name)
	_socket_detail=HBoxContainer.new()
	detail.add_child(_socket_detail)
	_detail = Style.label("Seleccioná una pieza para ver sus atributos.",15)
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var details_stack := VBoxContainer.new()
	details_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail.add_child(details_stack)
	_comparison = VBoxContainer.new()
	_comparison.add_theme_constant_override("separation",4)
	details_stack.add_child(_comparison)
	_comparison.add_child(Style.label("CAMBIO AL EQUIPAR",14,Style.BRONZE))
	_comparison_rows=CompareRows.new()
	_comparison.add_child(_comparison_rows)
	_comparison.hide()
	_compare_hint = Style.label("",12,Style.MUTED)
	_compare_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	details_stack.add_child(_compare_hint)
	details_stack.add_child(HSeparator.new())
	details_stack.add_child(_detail)
	_equip_button = Button.new()
	Style.Jade.action(_equip_button)
	_equip_button.text = "Equipar"
	_equip_button.custom_minimum_size.y = 40
	_equip_button.pressed.connect(_equip)
	_layout.actions.add_child(_equip_button)
	_remove_button = Button.new()
	_remove_button.text = "Desequipar"
	_remove_button.custom_minimum_size.y = 40
	_remove_button.pressed.connect(_unequip)
	_layout.actions.add_child(_remove_button)
	_favorite_button=Button.new()
	_favorite_button.text="Marcar favorito"
	_favorite_button.tooltip_text="Protege esta instancia contra venta, reciclaje, extracción, ascenso, transmutación y reforja."
	_favorite_button.pressed.connect(_toggle_favorite)
	_favorite_button.visible=workshop!=null and workshop.ready()
	_layout.actions.add_child(_favorite_button)
	_drop_button=Button.new()
	_drop_button.text="Tirar al suelo"
	_drop_button.tooltip_text="Sólo piezas sin gemas, modificaciones ni favorito. Se pierde al abandonar la zona."
	_drop_button.visible=drop_provider.is_valid()
	_drop_button.pressed.connect(_drop_selected)
	_layout.actions.add_child(_drop_button)
	panel.visibility_changed.connect(func():if not panel.visible:_drop_pending="")
	message = Style.label("Clic derecho para equipar o desequipar",15,Style.MUTED)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var feedback_scroll := ScrollContainer.new()
	feedback_scroll.custom_minimum_size.y = 46
	feedback_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	message.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	feedback_scroll.add_child(message)
	_layout.actions.add_child(feedback_scroll)
	bag_list = ItemList.new()
	gear_list = ItemList.new()
	panel.add_child(bag_list)
	panel.add_child(gear_list)
	bag_list.hide()
	gear_list.hide()
	get_viewport().size_changed.connect(_fit)
	_fit()
	panel.hide()
	if workshop!=null and workshop.ready():workshop.changed.connect(_refresh_if_open)
	else:inventory.changed.connect(_refresh_if_open)
	refresh()

func _fit() -> void:
	_layout.fit(panel)

func _dismiss_detail() -> void:
	_drop_pending = ""
	_selected_kind = ""
	_selected_key = ""
	_layout.inspect(false)
	refresh()
	for slot in _bag_grid.get_children()+_gear_grid.get_children():
		if not slot.disabled:
			slot.grab_focus.call_deferred()
			return
	_search.grab_focus()

func _refresh_if_open()->void:
	if panel.visible:refresh()

func _socket_text(item:Dictionary)->String:
	var sockets:Array=_socket_rows.get(item.get("id",""),[])
	if sockets.is_empty():return ""
	var lines:=PackedStringArray()
	for gem in sockets:
		lines.append("◇ Libre" if gem==null else "◆ %s · R%d"%[str(gem.type).capitalize(),int(gem.rank)])
	return "\n".join(lines)

func _gem_selected(id:String)->void:
	if panel.visible and _loose_gems.has(id) and open_gem.is_valid():open_gem.call(id)

func _refresh_gems()->void:
	_socket_rows.clear()
	_loose_gems.clear()
	if workshop==null or not workshop.ready():return
	var shop:Dictionary=workshop.snapshot().get("shop",{})
	for wrapper in shop.get("items",[]):_socket_rows[wrapper.original.id]=wrapper.sockets
	if _gem_grid==null:return
	for child in _gem_grid.get_children():
		_gem_grid.remove_child(child)
		child.queue_free()
	for gem in shop.get("loose",[]):
		_loose_gems[gem.id]=gem
		var tile:=Button.new()
		tile.custom_minimum_size=Vector2(46,42)
		tile.icon=_symbols.gem_icon(gem)
		tile.expand_icon=true
		tile.add_theme_constant_override("icon_max_width",28)
		tile.text="R%d"%int(gem.rank)
		tile.tooltip_text="%s · rango %d\nClic para elegir dónde engarzar"%[str(gem.type).capitalize(),int(gem.rank)]
		tile.pressed.connect(_gem_selected.bind(gem.id))
		_gem_grid.add_child(tile)
	_gem_count.text="GEMAS · %d"%_loose_gems.size()
	if _loose_gems.is_empty():_gem_grid.add_child(Style.label("No hay gemas sueltas",13,Style.MUTED))

func _identity(item: Dictionary) -> Dictionary:
	return identity_provider.call(item) if not item.is_empty() and identity_provider.is_valid() and item.has("baseId") else {}

func _rarity(item: Dictionary, identity: Dictionary = {}) -> Color:
	var rarity := str(item.get("displayRarity","")).to_lower()
	if "primordial" in rarity: return Color("#efaaa5")
	if identity.get("set") is Dictionary: return Color("#83cca2")
	if item.get("quality")=="ancestral": return Color("#ffe3ad")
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
	tile.custom_minimum_size = dimensions
	tile.disabled = item.is_empty()
	var base_id := str(item.get("baseId",item.get("base_id","")))
	var slot := str(item.get("slot",Catalog.base(base_id).get("slot",key if kind=="gear" else "")))
	var identity:=_identity(item)
	tile.icon = _symbols.illustration(slot) if item.is_empty() and kind=="gear" else _symbols.item_icon(item,identity)
	var rarity := _rarity(item,identity)
	Layout.style_slot(tile,kind=="gear",rarity,not item.is_empty() and _selected_kind==kind and _selected_key==key)
	if kind=="gear" and key=="arma": Layout.hang_weapon(tile,base_id)
	if item.is_empty():
		tile.tooltip_text = text+" · Sin equipar" if kind=="gear" else "Espacio libre"
	if not item.is_empty():
		tile.tooltip_text = _symbols.item_title(item,identity,inventory.label_for(item))+"\n"+inventory.details_for(item)
		if workshop!=null and workshop.ready() and workshop.is_favorite(str(item.id)):
			tile.tooltip_text+="\n★ Favorito · protegido"
			var marker:=Style.label("★",15,Style.BRONZE)
			tile.add_child(marker)
			marker.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
			marker.offset_left=-18
			marker.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var sockets:=_socket_text(item)
		if not sockets.is_empty():
			tile.tooltip_text+="\n"+sockets
			var dots:=Style.label("".join(_socket_rows[item.id].map(func(g):return "◇" if g==null else "◆")),12,Color("#8ed9ed"))
			tile.add_child(dots)
			dots.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
			dots.offset_left=-40
			dots.offset_top = -39 if kind=="gear" else -18
			dots.offset_bottom = -21 if kind=="gear" else 0
			dots.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
			dots.mouse_filter=Control.MOUSE_FILTER_IGNORE
		tile.tooltip_text+="\nClic derecho: "+("equipar" if kind=="bag" else "desequipar")
		if kind=="bag" and compare_provider.is_valid():
			var base_tooltip:=tile.tooltip_text
			tile.mouse_entered.connect(func():
				if is_instance_valid(tile) and panel.visible:
					tile.tooltip_text=base_tooltip+_hover_comparison(str(item.id)))
		tile.pressed.connect(_select.bind(kind,key))
		tile.gui_input.connect(func(event):
			if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT and panel.visible:
				tile.accept_event()
				_quick_action.call_deferred(kind,key,str(item.id)))
	return tile

func refresh() -> void:
	if bag_list == null: return
	_comparison_cache.clear()
	_refresh_gems()
	bag_list.clear()
	gear_list.clear()
	for container in [_bag_grid,_gear_grid]:
		for child in container.get_children():
			container.remove_child(child)
			child.queue_free()
	var bag: Array = inventory.bag()
	var equipment: Dictionary = inventory.equipment()
	_stats_summary.text = "Equipo  %d/%d"%[equipment.size(),SLOTS.size()]
	var wallet: Variant = null
	if workshop!=null and workshop.ready() and workshop.has_method("wallet_gold"):
		wallet = workshop.wallet_gold()
	_layout.update_hero(inventory.character_class,inventory.level,wallet)
	var total:int=bag.size()
	if inventory.mode()=="loot2": bag=bag.filter(func(item): return Filters.matches(item,_filter))
	var query:=_search.text.strip_edges().to_lower()
	if not query.is_empty(): bag=bag.filter(func(item): return inventory.label_for(item).to_lower().contains(query) or _symbols.item_title(item,_identity(item),_name(item)).to_lower().contains(query))
	if _sort.selected>0:
		bag.sort_custom(func(a,b):
			var ak:=_sort_key(a)
			var bk:=_sort_key(b)
			return ak<bk if ak!=bk else str(a.id)<str(b.id))
	_capacity.text = "Mochila   %d / %d" % [total,inventory.capacity]
	if bag.size()!=total: _capacity.text+=" · %d visibles"%bag.size()
	if _selected_kind=="bag" and not bag.any(func(item):return item.id==_selected_key):
		_selected_kind=""
		_selected_key=""
		if _search.has_focus(): _layout.inspect(false)
	for i in range(SLOTS.size()):
		var slot: String = SLOTS[i]
		var item: Dictionary = equipment.get(slot,{})
		var tile := _tile(SLOT_NAMES[i],item,"gear",slot,Vector2.ZERO)
		Layout.place_gear(_gear_grid,tile,slot,SLOT_NAMES[i])
		if not item.is_empty():
			var index := gear_list.add_item(slot+": "+inventory.label_for(item))
			gear_list.set_item_metadata(index,slot)
			gear_list.set_item_tooltip(index,inventory.details_for(item))
			if _selected_kind == "gear" and _selected_key == slot: gear_list.select(index)
	for i in range(inventory.capacity):
		var item: Dictionary = bag[i] if i < bag.size() else {}
		var id := str(item.get("id",""))
		var tile := _tile("",item,"bag",id,Vector2.ONE*(Layout.PITCH-Layout.GAP))
		_bag_grid.add_child(tile)
		if not item.is_empty():
			var index := bag_list.add_item(inventory.label_for(item))
			bag_list.set_item_metadata(index,id)
			bag_list.set_item_tooltip(index,inventory.details_for(item))
			if _selected_kind == "bag" and _selected_key == id: bag_list.select(index)
	_show_detail()

func _sort_key(item:Dictionary)->String:
	match _sort.selected:
		1:
			var rarity:=str(item.get("rarity",""))
			var idx:=Filters.RARITIES.find(rarity)
			return "%02d:%s"%[99-idx,_name(item).to_lower()]
		2: return _name(item).to_lower()
		3: return str(item.get("slot",Catalog.base(str(item.get("base_id",""))).get("slot","")))+":"+_name(item).to_lower()
	return ""

func _quick_action(kind:String,key:String,expected_id:String)->void:
	if not panel.visible: return
	if kind=="gear" and str(inventory.equipment().get(key,{}).get("id",""))!=expected_id: return
	if kind=="bag" and not inventory.bag().any(func(item): return item.id==expected_id): return
	_select(kind,key)
	if kind=="bag": _equip()
	elif kind=="gear": _unequip()

func _select(kind: String, key: String) -> void:
	var focused := panel.get_viewport().gui_get_focus_owner()
	var restore := focused!=null and (_gear_grid.is_ancestor_of(focused) or _bag_grid.is_ancestor_of(focused))
	_layout.inspect(true)
	message.text = "Clic derecho para equipar o desequipar"
	_drop_pending=""
	_selected_kind = kind
	_selected_key = key
	refresh()
	if restore or not _layout.page.visible:
		_focus_selection.call_deferred()

func _focus_selection() -> void:
	# A right click may have equipped the item and rebuilt both controls
	# in the same frame. Resolve the live button only after the swap.
	if not panel.visible or not _layout.inspector.visible: return
	if not _layout.page.visible:
		_layout.dismiss.grab_focus()
		return
	var selected := bag_list.get_selected_items()
	var index := SLOTS.find(_selected_key) if _selected_kind=="gear" else (-1 if selected.is_empty() else selected[0])
	var grid: Control = _gear_grid if _selected_kind=="gear" else _bag_grid
	if index>=0 and index<grid.get_child_count():
		var button := grid.get_child(index) as Button
		if not button.disabled: button.grab_focus()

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
	if _favorite_button!=null and workshop!=null and workshop.ready():
		_favorite_button.disabled=item.is_empty()
		_favorite_button.text="Quitar favorito" if not item.is_empty() and workshop.is_favorite(str(item.id)) else "Marcar favorito"
	if _drop_button!=null:
		_drop_button.disabled=item.is_empty() or _selected_kind!="bag" or workshop==null or not workshop.ready() or not workshop.can_drop(str(item.id))
		_drop_button.text="Confirmar tirar" if not _drop_pending.is_empty() and _drop_pending==str(item.get("id","")) else "Tirar al suelo"
	_show_comparison(item)
	var identity:=_identity(item)
	_item_name.text = "Elegí una pieza" if item.is_empty() else _symbols.item_title(item,identity,_name(item))
	_item_name.tooltip_text=_item_name.text
	_item_art.texture=_symbols.item_icon(item,identity)
	var aspect := ArsenalView.describe(item)
	var previewed := _weapon_preview.display(aspect)
	_item_art.visible = not previewed and _item_art.texture != null
	_item_name.add_theme_color_override("font_color",Style.BRONZE if item.is_empty() else _rarity(item,identity))
	_detail.text = "Seleccioná un objeto de la mochila o del equipo." if item.is_empty() else inventory.details_for(item).trim_prefix(_name(item)+"\n")
	if previewed:
		_detail.text = "Aspecto " + str(aspect.style) + " · Tocá el modelo para girar\n" + _detail.text
		if _selected_kind == "bag":
			var current := ArsenalView.describe(inventory.equipment().get("arma", {}))
			if not current.is_empty():
				_detail.text = "En mano · " + str(current.label) + "\n" + _detail.text
	for child in _socket_detail.get_children():
		_socket_detail.remove_child(child)
		child.queue_free()
	if not item.is_empty():
		for gem in _socket_rows.get(item.id,[]):
			if gem==null:
				var slot:=Style.label("◇ Libre",13,Style.MUTED)
				_socket_detail.add_child(slot)
			else:
				var icon:=TextureRect.new()
				icon.texture=_symbols.gem_icon(gem)
				icon.custom_minimum_size=Vector2(30,30)
				icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
				icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				icon.tooltip_text="%s · R%d"%[str(gem.type).capitalize(),int(gem.rank)]
				_socket_detail.add_child(icon)
	if item.is_empty():
		_selected_kind = ""
		_selected_key = ""

func _comparison_for(id:String)->Dictionary:
	if not compare_provider.is_valid():return {}
	if not _comparison_cache.has(id):_comparison_cache[id]=compare_provider.call(id)
	return _comparison_cache[id]

func _hover_comparison(id:String)->String:
	var readout:=CompareReadout.project(_comparison_for(id))
	if not readout.available: return "\n"+readout.reason
	var lines:=PackedStringArray(["","AL EQUIPAR"])
	for metric in readout.rows:
		lines.append(metric.summary)
	return "\n".join(lines)

func _show_comparison(item: Dictionary) -> void:
	_compare_hint.text = ""
	_compare_hint.tooltip_text = ""
	if item.is_empty() or _selected_kind != "bag" or not compare_provider.is_valid():
		_comparison_rows.clear()
		_comparison.hide()
		return
	var result: Dictionary = _comparison_for(str(item.id))
	_comparison.show()
	_comparison_rows.refresh(result)
	if not CompareReadout.project(result).available: return
	var equipment: Dictionary = inventory.equipment()
	var previous: Dictionary = equipment.get(item.get("slot",""),{})
	_compare_hint.text = "Reemplaza: "+_name(previous) if not previous.is_empty() else "Ranura vacía"
	_compare_hint.tooltip_text = "Comparación sin efectos temporales"

func toggle() -> bool:
	panel.visible = not panel.visible
	if panel.visible:
		refresh()
		_layout.inspect(not _selected_key.is_empty())
	return panel.visible

func _equip() -> void:
	var chosen := bag_list.get_selected_items()
	if chosen.size() > 0:
		var id: String = bag_list.get_item_metadata(chosen[0])
		if not inventory.equip(id):
			message.text = "Revisá clase, nivel y requisitos del equipo."
			return
		var equipped: Dictionary = inventory.equipment()
		for slot in equipped:
			if equipped[slot].id == id:
				_select("gear", slot)
				var aspect := ArsenalView.describe(equipped[slot])
				message.text = "Equipado · " + str(aspect.label) if not aspect.is_empty() else "Equipado · estadísticas actualizadas."
				return

func _unequip() -> void:
	var chosen := gear_list.get_selected_items()
	if chosen.size() > 0:
		var slot: String = gear_list.get_item_metadata(chosen[0])
		message.text = "Desequipado." if inventory.unequip(slot) else "Mochila llena."

func _toggle_favorite() -> void:
	if not panel.visible or workshop==null or not workshop.ready(): return
	var id: String=""
	if _selected_kind=="gear":
		id=str(inventory.equipment().get(_selected_key,{}).get("id",""))
	elif _selected_kind=="bag": id=_selected_key
	if not id.is_empty() and inventory.owns(id):
		var marked: bool=not workshop.is_favorite(id)
		if workshop.set_favorite(id,marked):
			message.text="Pieza protegida como favorita." if marked else "Protección de favorito retirada."

func _drop_selected()->void:
	if not panel.visible or _selected_kind!="bag" or not drop_provider.is_valid() or workshop==null or not workshop.can_drop(_selected_key):return
	var id:=_selected_key
	if _drop_pending!=id:
		_drop_pending=id
		_drop_button.text="Confirmar tirar"
		message.text="Confirmá para dejar esta pieza en el suelo. Recuperable con E antes de salir de la zona."
		return
	_drop_pending=""
	var ok:bool=drop_provider.call(id)
	refresh()
	message.text="Pieza en el suelo." if ok else "No se puede tirar aquí o la pieza está protegida."
