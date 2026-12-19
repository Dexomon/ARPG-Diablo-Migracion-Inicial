extends CanvasLayer
## Presentation over the existing workshop authority. No private wallet writes.
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Symbols = preload("res://scripts/ui/obsidian/gear_art.gd")
const Service=preload("res://scripts/ui/service_layout.gd")
const RECIPES := [["arma","Armas"],["casco","Cascos"],["pecho","Armaduras"],["guantes","Guantes"],["botas","Botas"],["anillo","Anillos"],["amuleto","Amuletos"]]
const CURRENCIES := {"gold":"Oro","dust":"Polvo","metal":"Metal","essence":"Esencia","shards":"Fragmentos"}
var authority
var inventory
var open_workshop: Callable
var open_gems: Callable
var open_trade: Callable
var _trade_button: Button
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
var _mode:=0
var _tabs:Array[Button]=[]
var _pending: Dictionary = {}
var _last_quote: Dictionary = {}
const Showpiece = preload("res://scripts/ui/obsidian/showpiece.gd")
var _showpiece := Showpiece.new()
var _section_name: Label
var _quote_line: Label

func _ready() -> void:
	layer = 6
	panel = Style.panel(self)
	panel.theme=Service.theme()
	var body := Style.stack(panel,"Herrero","Esc · cerrar","")
	_title = panel.find_child("MenuTitle",true,false) as Label
	var header := _title.get_parent()
	_trade_button = Style.button(header,"Comerciar",func():
		if open_trade.is_valid(): open_trade.call(_role))
	_trade_button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_balance = Style.pin(body,"",Style.ACCENT,16)
	_balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_tabs=Service.tabs(body,["Fabricar","Reciclar","Mejorar"],_set_mode)
	var columns := HBoxContainer.new()
	body.add_child(columns)
	var recipes := Style.section(columns,"Recetas y piezas")
	_section_name = recipes.get_child(0) as Label
	_search=LineEdit.new()
	_search.placeholder_text="Buscar receta u objeto"
	recipes.add_child(_search)
	_search.text_changed.connect(func(_text): refresh())
	_list = Style.list(recipes,1,220,220)
	Service.grid(_list,3,112)
	_list.item_selected.connect(func(_i): _inspect())
	columns.add_child(_showpiece)
	var fit := func(): _showpiece.visible = panel.size.x >= 950
	panel.resized.connect(fit)
	fit.call()
	var details := Style.section(columns,"Detalle")
	details.custom_minimum_size.x=240
	_quote_line = Style.label(details,"",Style.ACCENT,18)
	details.add_child(HSeparator.new())
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.custom_minimum_size.y = 156
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	details.add_child(scroll)
	_details = Style.label(scroll,"Elegí una receta.")
	_details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_workshop=Style.button(details,"Afijos y reforja",func(): if open_workshop.is_valid():open_workshop.call())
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
	Style.Jade.action(_confirm)
	_confirm.custom_minimum_size.x = 195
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
		_mode=0
		Service.select_tab(_tabs,0)
		refresh()

func _set_mode(index:int)->void:
	_mode=index
	Service.select_tab(_tabs,index)
	refresh()

func _operation()->String:
	return ["fabricate","salvage","star"][_mode]

func _action_caption()->String:
	return ["Fabricar pieza","Reciclar pieza","Mejorar estrella"][_mode]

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
	_showpiece.reset()
	_quote_line.text = ""
	_details.text = ""
	_confirm.disabled=true
	_confirm.text=_action_caption()
	_message.text=""
	var state: Dictionary = authority.snapshot()
	if state.is_empty(): return
	_balance.text = "Oro: %d · Metal: %d · Esencia: %d · Fragmentos: %d" % [state.shop.wallet.gold,state.economy.stock.metal,state.economy.stock.essence,state.economy.stock.shards]
	var merchant:=_role=="mercader"
	_title.text = "Mercader" if merchant else ("Armero" if _role=="armero" else "Herrero")
	_section_name.text = "Mochila" if merchant else ["Recetas","Mochila","Mochila y equipo"][_mode]
	_trade_button.visible=open_trade.is_valid() and not merchant
	_workshop.visible=not merchant
	_gems.visible=not merchant
	_confirm.visible=not merchant
	_cancel_button.visible=not merchant
	if merchant:
		for item in inventory.bag():
			if not _search.text.strip_edges().is_empty() and not _search.text.strip_edges().to_lower() in inventory.label_for(item).to_lower(): continue
			var identity: Dictionary = authority.identity(item)
			var index := _list.add_item(inventory.label_for(item),_symbols.item_icon(item,identity))
			_list.set_item_metadata(index,item.duplicate(true))
		_details.text="Consulta de tu mochila. Compra, venta y recompra todavía no están habilitadas; no se modificarán tus objetos."
		_message.text="Mercancía y precios pendientes de la autoridad comercial."
	elif _mode==0:
		for recipe in RECIPES:
			if not _search.text.strip_edges().is_empty() and not _search.text.strip_edges().to_lower() in (str(recipe[0])+" "+str(recipe[1])).to_lower(): continue
			var index := _list.add_item(recipe[1],_symbols.illustration(recipe[0]))
			_list.set_item_metadata(index,recipe[0])
		_details.text="Elegí una receta. Resultado aleatorio compatible con tu clase y nivel."
	else:
		var items:Array=inventory.bag()
		if _mode==2: items.append_array(inventory.equipment().values())
		for item in items:
			var title:String=inventory.label_for(item)
			if not _search.text.strip_edges().is_empty() and not _search.text.strip_edges().to_lower() in title.to_lower():continue
			var protected:bool=authority.is_favorite(item.id)
			var identity: Dictionary = authority.identity(item)
			var idx:=_list.add_item(("★ " if protected else "")+title,_symbols.item_icon(item,identity))
			_list.set_item_metadata(idx,item.duplicate(true))
			_list.set_item_tooltip(idx,inventory.details_for(item))
		_details.text="Elegí una pieza de la mochila para recuperar materiales." if _mode==1 else "Elegí una pieza para mejorar una estrella."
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
	_confirm.text=_action_caption()
	var selected:=_list.get_selected_items()
	if selected.size()!=1:return
	var value:Variant=_list.get_item_metadata(selected[0])
	if _role=="mercader":
		_showpiece.display(_list.get_item_text(selected[0]),_list.get_item_icon(selected[0]),value)
		_details.text=inventory.details_for(value)+"\n\nVenta no disponible todavía."
		return
	if _mode!=0:
		if not value is Dictionary:return
		var fields:Dictionary={"itemId":value.id}
		var quote:Dictionary=authority.quote(_operation(),fields)
		var inspected:Dictionary=authority.inspect(value.id)
		_showpiece.display(_list.get_item_text(selected[0]),_list.get_item_icon(selected[0]),value,int(inspected.get("stars",-1)))
		var materials_text := _amounts(quote.get("gain" if _mode==1 else "cost",{}))
		_quote_line.text = "Sin cotización" if materials_text.is_empty() else ("Recuperás  " if _mode==1 else "Coste  ") + materials_text
		_last_quote=quote.duplicate(true)
		var available:bool=not quote.is_empty() and (_mode==1 or _affordable(quote.get("cost",{}),authority.snapshot()))
		if _mode==1 and authority.is_favorite(value.id):available=false
		if _mode==1:
			for wrapper in authority.snapshot().shop.items:
				if wrapper.original.id==value.id and wrapper.sockets.any(func(g):return g!=null):available=false
		_details.text = inventory.details_for(value)
		if _mode == 2:
			_details.text += "\nEstrellas: %d/5" % int(inspected.get("stars",0))
		_message.text="Listo para revisar." if available else "Operación no disponible: revisá protección, gemas o materiales."
		_confirm.disabled=not available
		return
	if not value is String:return
	var fields:Dictionary={"slot":value}
	var quote: Dictionary=authority.quote("fabricate",fields)
	_showpiece.display(_list.get_item_text(selected[0]),_list.get_item_icon(selected[0]))
	_quote_line.text = "Sin cotización" if quote.is_empty() else "Coste  " + _amounts(quote.get("cost",{}))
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
	if not panel.visible or _role=="mercader" or _confirm.disabled:return
	var selected:=_list.get_selected_items()
	if selected.size()!=1:return
	var value:Variant=_list.get_item_metadata(selected[0])
	var fields:Dictionary={"slot":str(value)} if _mode==0 else {"itemId":value.id}
	var op:=_operation()
	var quote:Dictionary=authority.quote(op,fields)
	if quote.is_empty() or quote!=_last_quote or (_mode!=1 and not _affordable(quote.get("cost",{}),authority.snapshot())) or (_mode==0 and inventory.bag().size()>=inventory.capacity):
		_inspect()
		_message.text="La cotización o la capacidad cambió; revisá antes de fabricar."
		return
	if _pending.is_empty():
		_pending={"fields":fields,"quote":quote,"type":op}
		_confirm.text="Confirmar: "+_action_caption()
		_cancel_button.disabled=false
		_message.text="Confirmá: "+_amounts(quote.get("gain",{}) if _mode==1 else quote.get("cost",{}))
		return
	if _pending.fields!=fields or _pending.quote!=quote or _pending.type!=op:
		_inspect()
		return
	_pending.clear()
	var result:Dictionary=authority.execute(op,fields)
	refresh()
	_message.text="Operación rechazada; no se modificaron tus piezas ni recursos." if result.is_empty() else "Operación realizada. Revisá tu inventario."
