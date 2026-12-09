extends CanvasLayer
## Presentation over the existing workshop authority. No private wallet writes.
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
const Symbols = preload("res://scripts/ui/item_symbols.gd")
const RECIPES := [["arma","Armas"],["casco","Cascos"],["pecho","Armaduras"],["guantes","Guantes"],["botas","Botas"],["anillo","Anillos"],["amuleto","Amuletos"]]
const CURRENCIES := {"gold":"Oro","dust":"Polvo","metal":"Metal","essence":"Esencia","shards":"Fragmentos"}
var authority
var inventory
var open_workshop: Callable
var open_gems: Callable
var panel: PanelContainer
var _symbols = Symbols.new()
var _role := "herrero"
var _title: Label
var _balance: Label
var _list: ItemList
var _search: LineEdit
var _details: Label
var _message: Label
var _confirm: Button
var _cancel_button: Button
var _workshop: Button
var _gems: Button
var _pending: Dictionary = {}
var _last_quote: Dictionary = {}

func _ready() -> void:
	layer = 6
	panel = Style.panel(self)
	var body := Style.stack(panel,"Artesanos del Refugio","Esc · cerrar","Fabricación y servicios")
	_title = Style.label(body,"Herrería",Style.ACCENT,22)
	_balance = Style.pin(body,"",Style.ACCENT,14)
	var columns := HBoxContainer.new()
	body.add_child(columns)
	var recipes := Style.section(columns,"Catálogo")
	_search=LineEdit.new()
	_search.placeholder_text="Buscar receta u objeto"
	recipes.add_child(_search)
	_search.text_changed.connect(func(_text): refresh())
	_list = Style.list(recipes,1,220,220)
	_list.fixed_icon_size=Vector2i(44,44)
	_list.item_selected.connect(func(_i): _inspect())
	var details := Style.section(columns,"Detalle")
	details.custom_minimum_size.x=240
	_details = Style.label(details,"Elegí una receta.")
	_workshop=Style.button(details,"Mejoras, afijos y reciclaje",func(): if open_workshop.is_valid():open_workshop.call())
	_gems=Style.button(details,"Gemas y engarces",func(): if open_gems.is_valid():open_gems.call())
	var footer := HBoxContainer.new()
	var frame := body.get_parent().get_parent()
	frame.add_child(footer)
	_message = Style.label(footer,"",Style.MUTED,14)
	_message.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_cancel_button=Style.button(footer,"Cancelar",_cancel_confirmation)
	_cancel_button.size_flags_horizontal=Control.SIZE_SHRINK_END
	_cancel_button.disabled=true
	_confirm = Style.button(footer,"Fabricar pieza",_fabricate)
	_confirm.size_flags_horizontal=Control.SIZE_SHRINK_END
	_confirm.disabled=true
	panel.visibility_changed.connect(func():
		if not panel.visible:
			_pending.clear()
			_cancel_button.disabled=true)
	Style.focus_when_open(panel,_list)
	authority.changed.connect(_on_authority_changed)
	panel.hide()

func configure(role: String) -> void:
	_role = role if role in ["herrero","armero","mercader"] else "herrero"
	if is_instance_valid(panel):
		_search.set_text("")
		refresh()

func toggle() -> void:
	panel.visible = not panel.visible
	if panel.visible: refresh()

func _on_authority_changed() -> void:
	if panel.visible: refresh()

func _amounts(values: Dictionary) -> String:
	var lines: PackedStringArray = []
	for key in values:
		lines.append("%s %s" % [CURRENCIES.get(key,key),str(values[key])])
	return " · ".join(lines)

func _affordable(cost: Dictionary,state: Dictionary) -> bool:
	if cost.is_empty() or state.is_empty():return false
	for key in cost:
		var available: int = int(state.economy.stock.get(key,state.shop.wallet.get(key,0)))
		if available < int(cost[key]):return false
	return true

func _selected_key() -> String:
	var indices := _list.get_selected_items()
	if indices.size()!=1: return ""
	var value:Variant=_list.get_item_metadata(indices[0])
	if value is Dictionary:return str(value.get("id",""))
	return str(value)

func _cancel_confirmation() -> void:
	_inspect()

func refresh() -> void:
	var previous_key:=_selected_key()
	_pending.clear()
	_cancel_button.disabled=true
	_last_quote.clear()
	_list.clear()
	_confirm.disabled=true
	_confirm.text="Fabricar pieza"
	_message.text=""
	var state: Dictionary = authority.snapshot()
	if state.is_empty(): return
	_balance.text = "Oro: %d · Metal: %d · Esencia: %d · Fragmentos: %d" % [state.shop.wallet.gold,state.economy.stock.metal,state.economy.stock.essence,state.economy.stock.shards]
	var merchant:=_role=="mercader"
	_title.text="Mercader · inventario" if merchant else ("Armero" if _role=="armero" else "Herrería · recetas")
	_workshop.visible=not merchant
	_gems.visible=not merchant
	_confirm.visible=not merchant
	_cancel_button.visible=not merchant
	if merchant:
		for item in inventory.bag():
			if not _search.text.strip_edges().to_lower() in inventory.label_for(item).to_lower(): continue
			var identity: Dictionary = authority.identity(item)
			var index := _list.add_item(inventory.label_for(item),_symbols.item_icon(item,identity))
			_list.set_item_metadata(index,item.duplicate(true))
		_details.text="Consulta de tu mochila. Compra, venta y recompra todavía no están habilitadas; no se modificarán tus objetos."
		_message.text="Mercancía y precios pendientes de la autoridad comercial."
	else:
		for recipe in RECIPES:
			if not _search.text.strip_edges().to_lower() in (str(recipe[0])+" "+str(recipe[1])).to_lower(): continue
			var index := _list.add_item(recipe[1],_symbols.icon(recipe[0]))
			_list.set_item_metadata(index,recipe[0])
		_details.text="Elegí una categoría. La pieza resultante se genera según el nivel y las reglas de botín; no se garantiza un afijo ni una rareza concreta."
	if _list.item_count>0:
		var next_index:=0
		for i in _list.item_count:
			var value:Variant=_list.get_item_metadata(i)
			var key:String=str(value.get("id","")) if value is Dictionary else str(value)
			if key==previous_key:
				next_index=i
				break
		_list.select(next_index)
		_inspect()

func _inspect() -> void:
	_pending.clear()
	_cancel_button.disabled=true
	_last_quote.clear()
	_confirm.disabled=true
	_confirm.text="Fabricar pieza"
	var selected:=_list.get_selected_items()
	if selected.size()!=1:return
	var value:Variant=_list.get_item_metadata(selected[0])
	if _role=="mercader":
		_details.text=inventory.details_for(value)+"\n\nVenta no disponible todavía."
		return
	if not value is String:return
	var fields:Dictionary={"slot":value}
	var quote: Dictionary=authority.quote("fabricate",fields)
	_last_quote=quote.duplicate(true)
	var state:Dictionary=authority.snapshot()
	var full:bool=inventory.bag().size()>=inventory.capacity
	var available:=_affordable(quote.get("cost",{}),state)
	var materials:PackedStringArray=[]
	for key in quote.get("cost",{}):
		var owned:int=int(state.economy.stock.get(key,state.shop.wallet.get(key,0)))
		var required:int=int(quote.cost[key])
		materials.append("%s: %d / %d%s" % [CURRENCIES.get(key,key),owned,required," · Falta" if owned<required else ""])
	_details.text="%s · Nv. %d\nResultado aleatorio compatible con la clase.\nDisponible / necesario:\n%s" % [_list.get_item_text(selected[0]),inventory.level,"\n".join(materials) if not materials.is_empty() else "Receta no disponible"]
	_message.text="Mochila llena." if full else ("Materiales suficientes." if available else "Materiales insuficientes o receta no disponible.")
	_confirm.disabled=full or not available

func _fabricate() -> void:
	if _role=="mercader" or _confirm.disabled:return
	var selected:=_list.get_selected_items()
	if selected.size()!=1:return
	var fields:Dictionary={"slot":str(_list.get_item_metadata(selected[0]))}
	var quote:Dictionary=authority.quote("fabricate",fields)
	if quote.is_empty() or quote!=_last_quote or not _affordable(quote.get("cost",{}),authority.snapshot()) or inventory.bag().size()>=inventory.capacity:
		_inspect()
		_message.text="La cotización o la capacidad cambió; revisá antes de fabricar."
		return
	if _pending.is_empty():
		_pending={"fields":fields,"quote":quote}
		_confirm.text="Confirmar fabricación"
		_cancel_button.disabled=false
		_message.text="Confirmá: "+_amounts(quote.cost)
		return
	if _pending.fields!=fields or _pending.quote!=quote:
		_inspect()
		return
	_pending.clear()
	var result:Dictionary=authority.execute("fabricate",fields)
	refresh()
	_message.text="No se fabricó ninguna pieza; no se gastaron materiales." if result.is_empty() else "Pieza fabricada. Revisá tu inventario."
