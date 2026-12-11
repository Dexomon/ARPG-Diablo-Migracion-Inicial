extends PanelContainer
signal action_requested(request: Dictionary)
const Trade = preload("res://scripts/merchant_core/trade.gd")
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
const Art = preload("res://scripts/ui/item_symbols.gd")
const Service=preload("res://scripts/ui/service_layout.gd")
const TITLES := ["Comprar","Vender","Recomprar"]
const ERRORS := {"expired":"Oferta vencida","empty":"Sin existencias","protected":"Pieza protegida","capacity":"Mochila llena","funds":"Saldo insuficiente","overflow":"Saldo fuera de rango"}
var art := Art.new()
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

func _ready():
	theme = Service.theme()
	var frame := VBoxContainer.new()
	add_child(frame)
	frame.add_child(balance)
	balance.add_theme_font_size_override("font_size",20)
	_tabs=Service.tabs(frame,TITLES,_set_mode)
	var bar := HBoxContainer.new()
	frame.add_child(bar)
	bar.add_child(mode)
	for title in TITLES: mode.add_item(title)
	mode.hide()
	bar.add_child(search)
	search.placeholder_text = "Buscar pieza o ranura"
	search.size_flags_horizontal = SIZE_EXPAND_FILL
	var panels := HBoxContainer.new()
	frame.add_child(panels)
	panels.size_flags_vertical = SIZE_EXPAND_FILL
	var left:=Style.section(panels,"")
	stock_label=Style.label(left,"Mercancía",Service.GOLD,20)
	left.add_child(offers)
	Service.grid(offers,3,106)
	var right:=Style.section(panels,"Tu mochila")
	right.add_child(backpack)
	Service.grid(backpack,3,92)
	backpack.custom_minimum_size.y=210
	backpack.item_selected.connect(_select_bag)
	var scroll:=ScrollContainer.new()
	scroll.custom_minimum_size.y=160
	scroll.size_flags_vertical=SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	scroll.add_child(details)
	details.size_flags_horizontal=SIZE_EXPAND_FILL
	details.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	var footer := HBoxContainer.new()
	frame.add_child(footer)
	footer.add_child(cancel)
	cancel.text = "Cancelar"
	footer.add_child(confirm)
	confirm.text = "Confirmar"
	confirm.disabled = true
	cancel.pressed.connect(_clear)
	confirm.pressed.connect(_confirm)
	offers.item_selected.connect(_select)
	search.text_changed.connect(func(_s): _list())
	mode.item_selected.connect(_set_mode)

func configure(model: Dictionary, time_source: Callable, receipt_source: Callable) -> bool:
	if not time_source.is_valid() or not receipt_source.is_valid() or not data.is_empty(): return false
	clock = time_source
	receipt_provider = receipt_source
	return refresh(model)

func refresh(model: Dictionary) -> bool:
	if not clock.is_valid() or not Trade.valid(model): return false
	if not data.is_empty() and (model.characterId != data.characterId or model.merchantId != data.merchantId or model.revision <= data.revision): return false
	data = model.duplicate(true)
	sent = false
	balance.text = "Mercader%s   ·   Saldo: %d %s" % [" (simulación)" if data.fixture else "",data.balance,data.currency]
	_list()
	return true

func _clear():
	preview.clear()
	confirm.disabled = true
	confirm.text=TITLES[mode.selected] if mode.selected>=0 else "Confirmar"
	offers.deselect_all()
	details.text = "Elegí una pieza."

func _set_mode(index:int)->void:
	if index<0 or index>=TITLES.size():return
	mode.select(index)
	Service.select_tab(_tabs,index)
	_list()

func _select_bag(index:int)->void:
	var id:String=backpack.get_item_metadata(index)
	search.set_text("")
	_set_mode(1)
	for i in offers.item_count:
		if offers.get_item_metadata(i)==id:
			offers.select(i)
			_select(i)
			return

func _list():
	_clear()
	offers.clear()
	backpack.clear()
	stock_label.text=["Mercancía","Objetos para vender","Recompra de esta sesión"][mode.selected]
	for row in data.get("offers",[]):
		if row.action=="sell":
			var b:=backpack.add_item(("Protegido · " if row.protected else "")+row.name,art.icon(row.slot))
			backpack.set_item_metadata(b,row.id)
			backpack.set_item_tooltip(b,row.name+("\nProtegido" if row.protected else "\nSeleccioná para vender"))
	for row in data.get("offers",[]):
		if row.action != Trade.ACTIONS[mode.selected]: continue
		if not search.text.is_empty() and not search.text.to_lower() in (row.name+" "+row.slot).to_lower(): continue
		var idx := offers.add_item("%s · %d %s" % [row.name,row.price,data.currency],art.icon(row.slot))
		offers.set_item_metadata(idx,row.id)
		offers.set_item_tooltip(idx,row.name+"\n"+row.get("description","")+"\n"+str(row.price)+" "+data.currency+("\nProtegido" if row.protected else ""))

func _select(index: int):
	var id: String = offers.get_item_metadata(index)
	preview = Trade.quote(data,id,clock.call())
	for row in data.offers:
		if row.id == id:
			details.text = "%s · %s\n%s\nExistencias: %d\n%s: %d %s" % [row.name,row.slot,row.get("description",""),row.stock,TITLES[mode.selected],row.price,data.currency]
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
