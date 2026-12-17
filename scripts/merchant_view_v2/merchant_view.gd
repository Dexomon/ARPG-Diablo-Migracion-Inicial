extends PanelContainer
signal action_requested(request: Dictionary)
const Trade = preload("res://scripts/merchant_core/trade.gd")
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Art = preload("res://scripts/ui/obsidian/gear_art.gd")
const MerchantArt = preload("res://scripts/ui/obsidian/merchant_art.gd")
const Service=preload("res://scripts/ui/service_layout.gd")
const UX=preload("res://scripts/presentation_v2/merchant_ux/ux_model.gd")
const UX_ART="res://assets/edran_merchant_ux_v2/"
const TITLES := ["Comprar","Vender","Recomprar"]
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
var mode := OptionButton.new()
var search := LineEdit.new()
var offers := ItemList.new()
var details := Label.new()
var balance := Label.new()
var confirm := Button.new()
var cancel := Button.new()
var _tabs:Array[Button]=[]
var backpack:=ItemList.new()
var stock_label:Label
var bag_label:Label
var _ux_icons:Dictionary={}
var _offer_counts:Dictionary={}
var _bag_summary:Dictionary={}
const SLOT_IDS=UX.SLOT_IDS
const SLOT_LABELS=UX.SLOT_LABELS
var _slot_index:=0
var _slot_buttons:Array[Button]=[]
var compare_provider:Callable
var comparison:=VBoxContainer.new()
const Showpiece = preload("res://scripts/ui/obsidian/showpiece.gd")
var _showpiece := Showpiece.new()

func _ready():
	theme = Service.theme()
	add_theme_stylebox_override("panel",Style.box(Color.TRANSPARENT,Color.TRANSPARENT,6,0))
	clip_contents=true
	var frame := VBoxContainer.new()
	frame.add_theme_constant_override("separation",5)
	add_child(frame)
	frame.add_child(balance)
	balance.add_theme_font_size_override("font_size",20)
	balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	balance.add_theme_color_override("font_color",Style.ACCENT)
	_tabs=Service.tabs(frame,TITLES,_set_mode)
	var types:=HFlowContainer.new()
	frame.add_child(types)
	var group:=ButtonGroup.new()
	for i in SLOT_IDS.size():
		var b:=Button.new()
		b.text=SLOT_LABELS[i]
		b.toggle_mode=true
		b.button_group=group
		b.set_pressed_no_signal(i==0)
		b.icon=_ux_icon("all") if i==0 else art.illustration(SLOT_IDS[i])
		b.add_theme_constant_override("icon_max_width",20)
		b.pressed.connect(_set_slot.bind(i))
		types.add_child(b)
		_slot_buttons.append(b)
	var bar := HBoxContainer.new()
	frame.add_child(bar)
	bar.add_child(mode)
	for title in TITLES: mode.add_item(title)
	mode.hide()
	bar.add_child(search)
	search.placeholder_text = "Buscar pieza o ranura"
	search.max_length=128
	search.size_flags_horizontal = SIZE_EXPAND_FILL
	var panels := HBoxContainer.new()
	frame.add_child(panels)
	panels.size_flags_vertical = SIZE_EXPAND_FILL
	var left:=VBoxContainer.new()
	left.size_flags_horizontal=SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio=1.7
	panels.add_child(left)
	var heading:=HBoxContainer.new()
	left.add_child(heading)
	stock_label=Style.label(heading,"Mercancía",Service.GOLD,18)
	stock_label.size_flags_horizontal=SIZE_EXPAND_FILL
	stock_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	_model_button.text="Ver en 3D"
	_model_button.toggle_mode=true
	_model_button.hide()
	_model_button.toggled.connect(_change_preview)
	heading.add_child(_model_button)
	left.add_child(offers)
	_configure_list(offers)
	panels.add_child(_showpiece)
	var fit := func():
		_showpiece.visible = size.x >= 950
		_model_button.visible = _showpiece.visible and _illustrations.has(_selected_id)
	resized.connect(fit)
	fit.call()
	var right:=VBoxContainer.new()
	right.size_flags_horizontal=SIZE_EXPAND_FILL
	right.size_flags_stretch_ratio=1.0
	right.custom_minimum_size.x=220
	panels.add_child(right)
	bag_label=Style.label(right,"Mochila",Service.GOLD,16)
	right.add_child(backpack)
	_configure_list(backpack)
	backpack.size_flags_stretch_ratio=.7
	backpack.item_selected.connect(_select_bag)
	var scroll:=ScrollContainer.new()
	scroll.size_flags_vertical=SIZE_EXPAND_FILL
	scroll.size_flags_stretch_ratio=1.2
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	var detail_body:=VBoxContainer.new()
	detail_body.size_flags_horizontal=SIZE_EXPAND_FILL
	scroll.add_child(detail_body)
	detail_body.add_child(details)
	detail_body.add_child(comparison)
	details.size_flags_horizontal=SIZE_EXPAND_FILL
	details.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var footer := HBoxContainer.new()
	frame.add_child(footer)
	footer.alignment=BoxContainer.ALIGNMENT_END
	footer.add_child(cancel)
	cancel.text = "Deseleccionar"
	footer.add_child(confirm)
	confirm.text = "Confirmar"
	confirm.custom_minimum_size=Vector2(180,40)
	Style.Jade.action(confirm)
	confirm.disabled = true
	cancel.pressed.connect(_clear)
	confirm.pressed.connect(_confirm)
	offers.item_selected.connect(_select)
	search.text_changed.connect(func(_s): _list())
	mode.item_selected.connect(_set_mode)

# Full-width rows, readable item and price; scroll only within each list.
func _configure_list(items:ItemList)->void:
	items.max_columns=1
	items.fixed_icon_size=Vector2i(40,40)
	items.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
	items.icon_mode=ItemList.ICON_MODE_LEFT
	items.max_text_lines=1
	items.custom_minimum_size=Vector2(0,64)
	items.size_flags_horizontal=SIZE_EXPAND_FILL
	items.size_flags_vertical=SIZE_EXPAND_FILL
	items.allow_reselect=true
	items.clip_contents=true

func configure(model: Dictionary, time_source: Callable, receipt_source: Callable) -> bool:
	if not time_source.is_valid() or not receipt_source.is_valid() or not data.is_empty(): return false
	clock = time_source
	receipt_provider = receipt_source
	return refresh(model)

func refresh(model: Dictionary) -> bool:
	if not clock.is_valid() or not Trade.valid(model): return false
	if not data.is_empty() and (model.characterId != data.characterId or model.merchantId != data.merchantId or model.revision <= data.revision): return false
	data = model.duplicate(true)
	_illustrations = MerchantArt.project(data,stock_source)
	sent = false
	balance.text = "Mercader%s   ·   Saldo: %d %s" % [" (simulación)" if data.fixture else "",data.balance,data.currency]
	_list()
	return true

func _clear():
	_selected_id = ""
	_model_button.hide()
	_model_button.set_pressed_no_signal(false)
	_model_button.text = "Ver en 3D"
	_showpiece.reset()
	preview.clear()
	confirm.disabled = true
	confirm.text=TITLES[mode.selected] if mode.selected>=0 else "Confirmar"
	offers.deselect_all()
	details.text = "Elegí una pieza para comparar con tu equipo."
	for child in comparison.get_children():
		comparison.remove_child(child)
		child.queue_free()

func _set_mode(index:int)->void:
	if index<0 or index>=TITLES.size():return
	mode.select(index)
	Service.select_tab(_tabs,index)
	_list()

func _set_slot(index:int)->void:
	if index<0 or index>=SLOT_IDS.size():return
	_slot_index=index
	for i in _slot_buttons.size():_slot_buttons[i].set_pressed_no_signal(i==index)
	_list()

func _slot_matches(row:Dictionary)->bool:
	return _slot_index==0 or row.slot==SLOT_IDS[_slot_index]

func _select_bag(index:int)->void:
	var id:String=backpack.get_item_metadata(index)
	search.set_text("")
	_set_mode(1)
	for i in offers.item_count:
		if offers.get_item_metadata(i)==id:
			offers.select(i)
			_select(i)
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

func _list():
	_clear()
	offers.clear()
	backpack.clear()
	_offer_counts.clear()
	for key in SLOT_IDS:_offer_counts[key]=0
	var bag_used:=0
	var query:=search.text.strip_edges().to_lower()
	var action:String=Trade.ACTIONS[mode.selected]
	for row in data.get("offers",[]):
		if row.action=="sell":
			bag_used+=1
			if _slot_matches(row):
				var b:=backpack.add_item(("Protegido · " if row.protected else "")+row.name,_offer_icon(row))
				backpack.set_item_metadata(b,row.id)
				backpack.set_item_tooltip(b,row.name+("\nProtegido" if row.protected else "\nSeleccioná para vender"))
		if row.action!=action:continue
		_offer_counts[""]+=1
		if _offer_counts.has(row.slot) and row.slot!="":_offer_counts[row.slot]+=1
		if not _slot_matches(row):continue
		if not query.is_empty() and not query in (row.name+" "+row.slot).to_lower():continue
		var idx:=offers.add_item("%d %s  |  %s"%[row.price,data.currency,row.name],_offer_icon(row))
		offers.set_item_metadata(idx,row.id)
		offers.set_item_tooltip(idx,row.name+"\n"+row.get("description","")+"\n"+str(row.price)+" "+data.currency+("\nProtegido" if row.protected else ""))
	for i in SLOT_IDS.size():
		_slot_buttons[i].text="%s (%d)"%[SLOT_LABELS[i],_offer_counts[SLOT_IDS[i]]]
	stock_label.text="%s · %d de %d"%[["Mercancía","Objetos para vender","Recompra de esta sesión"][mode.selected],offers.item_count,_offer_counts[SLOT_IDS[_slot_index]]]
	# Each sell row corresponds to one bag item; freeSlots is supplied by authority.
	_bag_summary=UX.bag_capacity(bag_used,bag_used+int(data.get("freeSlots",0)))
	bag_label.text=str(_bag_summary.get("text","Mochila"))
	if not _bag_summary.is_empty():bag_label.text+=" · %d libres"%_bag_summary.free
	if offers.item_count==0:
		details.text="No hay piezas en esta categoría o búsqueda." if not query.is_empty() or _slot_index!=0 else "No hay ofertas disponibles en esta pestaña."

func _select(index: int):
	var id: String = offers.get_item_metadata(index)
	for child in comparison.get_children():
		comparison.remove_child(child)
		child.queue_free()
	preview = Trade.quote(data,id,clock.call())
	for row in data.offers:
		if row.id == id:
			_selected_id = id
			_model_button.set_pressed_no_signal(false)
			_model_button.text = "Ver en 3D"
			_model_button.visible = _showpiece.visible and _illustrations.has(id)
			_showpiece.display(row.name,offers.get_item_icon(index))
			details.text = "%s · %s\n%s\nExistencias: %d\n%s: %d %s" % [row.name,row.slot,row.get("description",""),row.stock,TITLES[mode.selected],row.price,data.currency]
			if row.action in ["buy","buyback"] and compare_provider.is_valid():_show_compare(compare_provider.call(row.id,data.revision))
	if preview.has("error"): details.text += "\n"+ERRORS.get(preview.error,"Oferta no disponible")
	confirm.text=TITLES[mode.selected]+(" · %d %s"%[preview.price,data.currency] if not preview.has("error") else "")
	confirm.disabled = sent or preview.has("error")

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
