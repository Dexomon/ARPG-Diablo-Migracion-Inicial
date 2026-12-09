extends PanelContainer
signal action_requested(request: Dictionary)
const Trade = preload("res://scripts/merchant_core/trade.gd")
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
const Art = preload("res://scripts/ui/item_symbols.gd")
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

func _ready():
	theme = Style.theme()
	var frame := VBoxContainer.new()
	add_child(frame)
	frame.add_child(balance)
	var bar := HBoxContainer.new()
	frame.add_child(bar)
	bar.add_child(mode)
	for title in TITLES: mode.add_item(title)
	bar.add_child(search)
	search.placeholder_text = "Buscar pieza o ranura"
	search.size_flags_horizontal = SIZE_EXPAND_FILL
	var panels := HBoxContainer.new()
	frame.add_child(panels)
	panels.size_flags_vertical = SIZE_EXPAND_FILL
	panels.add_child(offers)
	offers.fixed_icon_size = Vector2i(32,32)
	offers.size_flags_horizontal = SIZE_EXPAND_FILL
	panels.add_child(details)
	details.size_flags_horizontal = SIZE_EXPAND_FILL
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
	mode.item_selected.connect(func(_i): _list())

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
	offers.deselect_all()
	details.text = "Elegí una pieza."

func _list():
	_clear()
	offers.clear()
	for row in data.get("offers",[]):
		if row.action != Trade.ACTIONS[mode.selected]: continue
		if not search.text.is_empty() and not search.text.to_lower() in (row.name+" "+row.slot).to_lower(): continue
		var idx := offers.add_item("%s · %d %s" % [row.name,row.price,data.currency],art.icon(row.slot))
		offers.set_item_metadata(idx,row.id)

func _select(index: int):
	var id: String = offers.get_item_metadata(index)
	preview = Trade.quote(data,id,clock.call())
	for row in data.offers:
		if row.id == id:
			details.text = "%s · %s\n%s\nExistencias: %d\n%s: %d %s" % [row.name,row.slot,row.get("description",""),row.stock,TITLES[mode.selected],row.price,data.currency]
	if preview.has("error"): details.text += "\n"+ERRORS.get(preview.error,"Oferta no disponible")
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
