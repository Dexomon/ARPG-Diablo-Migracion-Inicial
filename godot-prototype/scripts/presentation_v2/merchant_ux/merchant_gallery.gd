extends PanelContainer
## Standalone view-only gallery. No commerce callbacks. All data is explicitly fixture.
const Model=preload("res://scripts/presentation_v2/merchant_ux/ux_model.gd")
const Access=preload("res://scripts/presentation_v2/accessibility_bridge/accessibility_profile.gd")
const Art=preload("res://scripts/ui/item_symbols.gd")
const ROOT="res://assets/edran_merchant_ux_v2/"
var _art:=Art.new()
var _access:=Access.new()
var _data:Dictionary={}
var _slot:=""
var _action:="buy"
var _query:=""
var _categories:Array[Button]=[]
var _modes:Array[Button]=[]
var _list:ItemList
var _bag:ItemList
var _targets:ItemList
var _comparison:VBoxContainer
var _details:Label
var _capacity:Label
var _search:LineEdit
var _view:VBoxContainer
var _resources:Dictionary={}
func _label(parent:Node,value:String,large:bool=false)->Label:
	var l:=Label.new()
	l.text=value
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	if large: l.add_theme_font_size_override("font_size",20)
	parent.add_child(l)
	return l
func _icon(key:String)->Texture2D:
	if not _resources.has(key):
		var path:=ROOT+key+".svg"
		_resources[key]=load(path) as Texture2D if ResourceLoader.exists(path,"Texture2D") else null
	return _resources[key]
func _ready()->void:
	theme=_access.service_theme()
	_view=VBoxContainer.new()
	add_child(_view)
	_label(_view,"MERCADER · GALERÍA DE PRUEBA (sin compras)",true)
	var modes:=HFlowContainer.new()
	_view.add_child(modes)
	for i in range(3):
		var b:=Button.new()
		b.text=["Comprar","Vender","Recomprar"][i]
		b.toggle_mode=true
		b.set_pressed_no_signal(i==0)
		b.pressed.connect(_choose_mode.bind(i))
		modes.add_child(b)
		_modes.append(b)
	var cats:=HFlowContainer.new()
	_view.add_child(cats)
	for i in range(Model.SLOT_IDS.size()):
		var b:=Button.new()
		b.text=Model.SLOT_LABELS[i]
		b.icon=_icon("all") if i==0 else _art.icon(Model.SLOT_IDS[i])
		b.add_theme_constant_override("icon_max_width",24)
		b.toggle_mode=true
		b.set_pressed_no_signal(i==0)
		b.pressed.connect(_choose_slot.bind(i))
		cats.add_child(b)
		_categories.append(b)
	_search=LineEdit.new()
	_search.placeholder_text="Buscar pieza"
	_search.text_changed.connect(func(v:String): _query=v; _refresh())
	_view.add_child(_search)
	var columns:=HBoxContainer.new()
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_view.add_child(columns)
	var left:=VBoxContainer.new()
	left.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	left.size_flags_stretch_ratio=1.25
	columns.add_child(left)
	_label(left,"Mercancía",true)
	_list=ItemList.new()
	_list.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_list.max_columns=2
	_list.same_column_width=true
	_list.fixed_icon_size=Vector2i(40,40)
	_list.icon_mode=ItemList.ICON_MODE_TOP
	_list.item_selected.connect(_select_offer)
	left.add_child(_list)
	var right:=VBoxContainer.new()
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	columns.add_child(right)
	_capacity=_label(right,"Mochila",true)
	_bag=ItemList.new()
	_bag.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_bag.max_columns=6
	_bag.same_column_width=true
	_bag.fixed_icon_size=Vector2i(28,28)
	_bag.icon_mode=ItemList.ICON_MODE_TOP
	right.add_child(_bag)
	_label(right,"Engarces · equipado primero")
	_targets=ItemList.new()
	_targets.size_flags_vertical=Control.SIZE_EXPAND_FILL
	right.add_child(_targets)
	var scroll:=ScrollContainer.new()
	scroll.custom_minimum_size.y=150
	scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	right.add_child(scroll)
	_comparison=VBoxContainer.new()
	_comparison.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	scroll.add_child(_comparison)
	_details=_label(_comparison,"Seleccioná una oferta.")
	var disabled:=Button.new()
	disabled.text="Confirmar · sólo vista de prueba"
	disabled.disabled=true
	_view.add_child(disabled)
	_data=fixture()
	_refresh()
func fixture()->Dictionary:
	var rows:Array=[]
	for i in range(1,8):
		for j in range(3):
			rows.append({"id":"fixture/buy/%d/%d"%[i,j],"itemId":"fixture/item/%d/%d"%[i,j],"action":"buy","name":"Muestra "+Model.SLOT_LABELS[i]+" "+str(j+1),"slot":Model.SLOT_IDS[i],"price":100+i*20+j*5,"stock":1,"expiresAt":999999,"protected":false})
	for i in range(60):
		rows.append({"id":"fixture/sell/"+str(i),"itemId":"fixture/bag/"+str(i),"action":"sell","name":"Muestra "+str(i+1),"slot":Model.SLOT_IDS[1+i%7],"price":10,"stock":1,"expiresAt":999999,"protected":i%11==0})
	return {"characterId":"fixture","merchantId":"fixture","currency":"oro","revision":0,"balance":1000,"freeSlots":0,"fixture":true,"receipts":[],"offers":rows}
func preset(id:String)->bool:
	if not _access.preset(id): return false
	theme=_access.service_theme()
	return true
func _choose_mode(i:int)->void:
	_action=["buy","sell","buyback"][i]
	for n in range(_modes.size()): _modes[n].set_pressed_no_signal(n==i)
	_refresh()
func _choose_slot(i:int)->void:
	_slot=Model.SLOT_IDS[i]
	for n in range(_categories.size()): _categories[n].set_pressed_no_signal(n==i)
	_refresh()
func _refresh()->void:
	var result:=Model.filter_offers(_data,_action,_slot,_query)
	if result.is_empty(): return
	_list.clear()
	for row in result.rows:
		var i:=_list.add_item(row.name+" · "+str(row.price)+" "+result.currency,_art.icon(row.slot))
		_list.set_item_metadata(i,row.id)
		_list.set_item_tooltip(i,row.name+"\n"+str(row.price)+" "+result.currency+("\nProtegido" if row.protected else ""))
	for i in range(_categories.size()):
		_categories[i].text=Model.SLOT_LABELS[i]+" ("+str(result.counts[Model.SLOT_IDS[i]])+")"
	_bag.clear()
	for row in Model.filter_offers(_data,"sell",_slot).rows:
		var i:=_bag.add_item(("Protegido · " if row.protected else "")+row.name,_art.icon(row.slot))
		_bag.set_item_tooltip(i,row.name)
	_capacity.text=Model.bag_capacity(60,60).text
	_targets.clear()
	var fixtures:Array=[]
	for i in range(8):
		fixtures.append({"id":"socket/"+str(i),"name":"Muestra "+str(i+1),"slot":Model.SLOT_IDS[1+i%7],"equipped":i<3,"socketCount":i%3+1})
	var groups:=Model.socket_targets(fixtures)
	for row in groups.equipped+groups.bag:
		_targets.add_item(row.locationLabel+" · "+row.name+" · "+str(row.socketCount)+" huecos",_icon("equipped" if row.equipped else "bag"))
	_show_compare({})
func _select_offer(_index:int)->void:
	# No numerical fixture is labelled as actual character statistics.
	_show_compare({"available":true,"current":"Ejemplo de equipo","metrics":[{"name":"DPS de ejemplo","old":100.0,"new":112.0},{"name":"Vida de ejemplo","old":500.0,"new":480.0},{"name":"Resistencia de ejemplo","old":20.0,"new":20.0},{"name":"Armadura de ejemplo","old":30.0,"new":34.0}]})
func _show_compare(result:Dictionary)->void:
	for child in _comparison.get_children(): child.free()
	_details=_label(_comparison,"COMPARACIÓN · DATOS ILUSTRATIVOS",true)
	var display:=Model.comparison(result)
	if display.is_empty():
		_label(_comparison,"Seleccioná una oferta para ver el ejemplo.")
		return
	_label(_comparison,"Reemplaza: "+display.current)
	for row in display.rows:
		var line:=HBoxContainer.new()
		_comparison.add_child(line)
		var icon:=TextureRect.new()
		icon.texture=_icon(row.direction)
		icon.custom_minimum_size=Vector2(24,24)
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		line.add_child(icon)
		var label:=_label(line,"%s · %s → %s (%s)"%[row.name,row.oldText,row.newText,row.changeText])
		label.size_flags_horizontal=Control.SIZE_EXPAND_FILL
func inspection()->Dictionary:
	return {"offers":_list.item_count,"bag":_bag.item_count,"categories":_categories.size(),"targets":_targets.item_count,"action":_action,"slot":_slot,"fixture":true}
