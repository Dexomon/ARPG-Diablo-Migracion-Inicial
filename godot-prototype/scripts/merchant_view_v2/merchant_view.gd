extends PanelContainer
signal action_requested(request: Dictionary)
const Trade = preload("res://scripts/merchant_core/trade.gd")
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Art = preload("res://scripts/ui/obsidian/gear_art.gd")
const MerchantArt = preload("res://scripts/ui/obsidian/merchant_art.gd")
const Service=preload("res://scripts/ui/service_layout.gd")
const UX=preload("res://scripts/presentation_v2/merchant_ux/ux_model.gd")
const UX_ART="res://assets/edran_merchant_ux_v2/"
const TITLES := ["Armas","Equipamiento","Recomprar"]
const ACTION_LABEL := {"sell":"Vender","buy":"Comprar","buyback":"Recomprar"}
const Grid = preload("res://scripts/merchant_view_v2/trade_grid.gd")
const ERRORS := {"expired":"Oferta vencida","empty":"Sin existencias","protected":"Pieza protegida","capacity":"Mochila llena","funds":"Saldo insuficiente","overflow":"Saldo fuera de rango"}
var art := Art.new()
var stock_source
var _illustrations := {}
var _model_button := Button.new()
var _selected_id := ""
var data := {}
var clock: Callable
var receipt_provider: Callable
var preview := {}
var sent := false
var tab := 0
var search := LineEdit.new()
var offers := Grid.new()
var details := Label.new()
var balance := Label.new()
var confirm := Button.new()
var cancel := Button.new()
var _tabs:Array[Button]=[]
var backpack:=Grid.new()
var stock_label:Label
var bag_label:Label
var _ux_icons:Dictionary={}
var _offer_counts:Dictionary={}
var _bag_summary:Dictionary={}
const SLOT_IDS=UX.SLOT_IDS
const SLOT_LABELS=UX.SLOT_LABELS
var _slot_index:=0
var _filter := OptionButton.new()
var compare_provider:Callable
var comparison:=VBoxContainer.new()
const Showpiece = preload("res://scripts/ui/obsidian/showpiece.gd")
var _showpiece := Showpiece.new()

func _ready() -> void:
	theme = Service.theme()
	add_theme_stylebox_override("panel",Style.box(Color.TRANSPARENT,Color.TRANSPARENT,4,0))
	var frame := VBoxContainer.new()
	add_child(frame)
	_tabs = Service.tabs(frame,TITLES,_set_mode)
	var bar := HBoxContainer.new()
	frame.add_child(bar)
	bar.add_child(search)
	search.placeholder_text = "Buscar en la tienda"
	search.max_length = 128
	search.size_flags_horizontal = SIZE_EXPAND_FILL
	bar.add_child(_filter)
	for label in SLOT_LABELS: _filter.add_item(label)
	_filter.item_selected.connect(_set_slot)
	bar.add_child(balance)
	balance.add_theme_color_override("font_color",Style.ACCENT)
	var panels := HBoxContainer.new()
	panels.size_flags_vertical = SIZE_EXPAND_FILL
	panels.size_flags_stretch_ratio = 2.0
	frame.add_child(panels)
	stock_label = _column(panels,offers,"Mercancía")
	bag_label = _column(panels,backpack,"Mochila")
	offers.receive_sales(_can_drop_sale,_drop_sale)
	offers.item_selected.connect(_select)
	backpack.item_selected.connect(_select_bag)
	backpack.quick_sale.connect(_quick_sell)
	var lower := HBoxContainer.new()
	lower.size_flags_vertical = SIZE_EXPAND_FILL
	frame.add_child(lower)
	lower.add_child(_showpiece)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	lower.add_child(scroll)
	var detail_body := HBoxContainer.new()
	detail_body.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.add_child(detail_body)
	detail_body.add_child(details)
	details.size_flags_horizontal = SIZE_EXPAND_FILL
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_body.add_child(comparison)
	comparison.size_flags_horizontal = SIZE_EXPAND_FILL
	var footer := HBoxContainer.new()
	frame.add_child(footer)
	var hint := Style.label(footer,"Arrastrá a la tienda o usá Shift + clic izquierdo para vender.",Style.MUTED,14)
	hint.size_flags_horizontal = SIZE_EXPAND_FILL
	footer.add_child(_model_button)
	_model_button.text = "Ver en 3D"
	_model_button.toggle_mode = true
	_model_button.toggled.connect(_change_preview)
	footer.add_child(cancel)
	cancel.text = "Deseleccionar"
	footer.add_child(confirm)
	confirm.custom_minimum_size = Vector2(180,40)
	Style.Jade.action(confirm)
	cancel.pressed.connect(_clear)
	confirm.pressed.connect(_confirm)
	search.text_changed.connect(func(_s): _list())
	resized.connect(_fit)
	_fit()
	_clear()

func _column(parent: Control, grid: Grid, caption: String) -> Label:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel",Style.box(Color("#071310e8"),Color("#987d50"),6,1))
	panel.size_flags_horizontal = SIZE_EXPAND_FILL
	parent.add_child(panel)
	var body := VBoxContainer.new()
	panel.add_child(body)
	var label := Style.label(body,caption,Service.GOLD,17)
	label.add_theme_font_override("font",Style.Jade.DISPLAY)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	body.add_child(grid)
	return label

func _fit() -> void:
	_showpiece.visible = size.x >= 950 and size.y >= 520
	_model_button.visible = _showpiece.visible and _illustrations.has(_selected_id)

func configure(model: Dictionary, time_source: Callable, receipt_source: Callable) -> bool:
	if not time_source.is_valid() or not receipt_source.is_valid() or not data.is_empty(): return false
	clock = time_source
	receipt_provider = receipt_source
	return refresh(model)

func refresh(model: Dictionary) -> bool:
	if not clock.is_valid() or not Trade.valid(model): return false
	if not data.is_empty() and (model.characterId != data.characterId or model.merchantId != data.merchantId or model.revision <= data.revision): return false
	if data.get("merchantId") != model.merchantId:
		tab = 0
		Service.select_tab(_tabs,tab)
		_slot_index = 0
		search.text = ""
	data = model.duplicate(true)
	_illustrations = MerchantArt.project(data,stock_source)
	sent = false
	balance.text = ("Simulación · " if data.fixture else "")+"%d %s" % [data.balance,data.currency]
	_list()
	return true

func _clear() -> void:
	_selected_id = ""
	_model_button.hide()
	_model_button.set_pressed_no_signal(false)
	_model_button.text = "Ver en 3D"
	_showpiece.reset()
	preview.clear()
	confirm.disabled = true
	confirm.text = "Confirmar"
	offers.deselect_all()
	backpack.deselect_all()
	details.text = "Elegí una pieza para ver el precio y comparar."
	comparison.hide()
	for child in comparison.get_children():
		comparison.remove_child(child)
		child.queue_free()

func _set_mode(index: int) -> void:
	if index < 0 or index >= TITLES.size(): return
	tab = index
	Service.select_tab(_tabs,index)
	_slot_index = 0
	search.text = ""
	offers.scroll_vertical = 0
	_list()

func _set_slot(index: int) -> void:
	if index < 0 or index >= SLOT_IDS.size(): return
	_slot_index = index
	_list()

func _in_tab(row: Dictionary) -> bool:
	if tab == 2: return row.action == "buyback"
	return row.action == "buy" and (row.slot == "arma") == (tab == 0)

func _select_bag(index: int) -> void:
	_inspect(backpack,index)

func _select(index: int) -> void:
	_inspect(offers,index)

func _can_drop_sale(_where: Vector2, payload: Variant) -> bool:
	if sent or not payload is Dictionary or payload.get("bag") != backpack.get_instance_id(): return false
	if payload.get("revision") != data.get("revision") or not payload.get("offer") is String: return false
	for i in backpack.item_count:
		if backpack.get_item_metadata(i) == payload.offer: return true
	return false

func _drop_sale(where: Vector2, payload: Variant) -> void:
	if _can_drop_sale(where,payload):
		_quick_sell(payload.offer,payload.revision)

func _quick_sell(id: String, revision: int) -> void:
	if sent or revision != data.get("revision"): return
	for i in backpack.item_count:
		if backpack.get_item_metadata(i) == id:
			_select_bag(i)
			if preview.get("action") == "sell": _confirm()
			return

func _ux_icon(key:String)->Texture2D:
	if not _ux_icons.has(key):
		var path:=UX_ART+key+".svg"
		_ux_icons[key]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	return _ux_icons[key]

func _offer_icon(row: Dictionary) -> Texture2D:
	var entry: Dictionary = _illustrations.get(row.id,{})
	if entry.is_empty():
		return art.illustration(row.slot)
	return art.item_icon(entry.piece,entry.identity)

func _change_preview(use_model: bool) -> void:
	if not _illustrations.has(_selected_id):
		return
	for row in data.offers:
		if row.id != _selected_id:
			continue
		var piece: Dictionary = _illustrations[row.id].piece if use_model else {}
		_showpiece.display(row.name,_offer_icon(row),piece)
		_model_button.text = "Ver icono" if use_model else "Ver en 3D"
		return

func _list() -> void:
	if data.is_empty(): return
	_clear()
	offers.reset(data.revision,false)
	var refresh_bag: bool = backpack.displayed_revision != int(data.revision)
	if refresh_bag: backpack.reset(data.revision,true)
	_offer_counts.clear()
	for key in SLOT_IDS: _offer_counts[key] = 0
	var query := search.text.strip_edges().to_lower()
	for row in data.offers:
		if row.action == "sell":
			if refresh_bag: backpack.append_offer(row,_offer_icon(row),data.currency)
			continue
		if not _in_tab(row): continue
		_offer_counts[""] += 1
		if row.slot in SLOT_IDS: _offer_counts[row.slot] += 1
		if _slot_index != 0 and row.slot != SLOT_IDS[_slot_index]: continue
		if not query.is_empty() and not query in (row.name+" "+row.slot).to_lower(): continue
		offers.append_offer(row,_offer_icon(row),data.currency)
	for i in SLOT_IDS.size():
		var count: int = _offer_counts[SLOT_IDS[i]]
		_filter.set_item_text(i,"%s (%d)" % [SLOT_LABELS[i],count])
		_filter.set_item_disabled(i,i != 0 and count == 0)
	_filter.select(_slot_index)
	_filter.visible = tab != 0
	stock_label.text = "%s · %d" % [TITLES[tab],offers.item_count]
	_bag_summary = UX.bag_capacity(backpack.item_count,backpack.item_count+data.freeSlots)
	bag_label.text = _bag_summary.get("text","Mochila")
	var capacity: int = _bag_summary.get("capacity",60)
	offers.pad(capacity)
	if refresh_bag: backpack.pad(capacity)
	if offers.item_count == 0:
		details.text = "No hay coincidencias." if not query.is_empty() else ("No hay ventas para recomprar en este puesto." if tab == 2 else "No hay existencias.")

func _inspect(grid: Grid, index: int) -> void:
	if index < 0 or index >= grid.item_count: return
	_clear()
	grid.select(index)
	var id := grid.get_item_metadata(index)
	preview = Trade.quote(data,id,clock.call())
	for row in data.offers:
		if row.id != id: continue
		_selected_id = id
		_model_button.visible = _showpiece.visible and _illustrations.has(id)
		_showpiece.display(row.name,grid.get_item_icon(index))
		var verb: String = ACTION_LABEL[row.action]
		details.text = "%s · %s · %d %s\n%s" % [row.name,verb,row.price,data.currency,row.get("description","")]
		if row.action != "sell" and compare_provider.is_valid():
			comparison.show()
			_show_compare(compare_provider.call(id,data.revision))
		if preview.has("error"):
			details.text = ERRORS.get(preview.error,"Oferta no disponible")+"\n"+details.text
		confirm.text = verb+" · %d %s" % [row.price,data.currency]
		confirm.disabled = sent or preview.has("error")
		return

func _confirm():
	if sent or confirm.disabled: return
	var req := Trade.intent(data,preview,clock.call(),receipt_provider.call())
	confirm.disabled = true
	if req.is_empty():
		details.text = "Cotización vencida o recibo inválido. Revisá la oferta."
		return
	sent = true
	action_requested.emit(req)

func _show_compare(result:Dictionary)->void:
	Style.label(comparison,"AL EQUIPAR",Service.GOLD,17)
	var display:=UX.comparison(result)
	if display.is_empty():
		Style.label(comparison,"Comparación no disponible",Style.MUTED,13)
		return
	if not display.available:
		Style.label(comparison,str(display.reason),Style.MUTED,13)
		return
	Style.label(comparison,"Reemplaza: "+str(display.current),Style.MUTED,13)
	for i in display.rows.size():
		var metric:Dictionary=display.rows[i]
		var original:Dictionary=result.metrics[i]
		var delta:float=float(original.new)-float(original.old)
		var percent:float=delta/float(original.old)*100.0 if absf(float(original.old))>.00001 else 0.0
		var suffix:=" (%+.1f%%)"%percent if absf(float(original.old))>.00001 and is_finite(percent) else ""
		var color:=Color("#77c9a0") if metric.direction=="up" else (Color("#e39a90") if metric.direction=="down" else Style.MUTED)
		var row:=HBoxContainer.new()
		comparison.add_child(row)
		var icon:=TextureRect.new()
		icon.texture=_ux_icon(metric.direction)
		icon.custom_minimum_size=Vector2(22,22)
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		row.add_child(icon)
		var line:=Style.label(row,"%s  %s → %s   %s%s"%[metric.name,metric.oldText,metric.newText,metric.changeText,suffix],color,15)
		line.size_flags_horizontal=SIZE_EXPAND_FILL
		line.tooltip_text="Comparación sin efectos temporales"
