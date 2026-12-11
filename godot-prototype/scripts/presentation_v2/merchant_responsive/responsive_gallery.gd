extends PanelContainer
## Responsive read-only gallery; does not call Trade.quote/intent or emit purchases.
const UX=preload("res://scripts/presentation_v2/merchant_ux/ux_model.gd")
const Trade=preload("res://scripts/merchant_core/trade.gd")
const Art=preload("res://scripts/ui/item_symbols.gd")
const ROOT="res://assets/edran_merchant_responsive_v2/"
const ACTIONS=["buy","sell","buyback"]
const LABELS=["Comprar","Vender","Recomprar"]
var _art:=Art.new()
var _model:Dictionary={}
var _extras:Dictionary={}
var _comparisons:Dictionary={}
var _selection:=""
var _action:=0
var _slot:=0
var _search:LineEdit
var _category:OptionButton
var _mode:OptionButton
var _list:VBoxContainer
var _detail:VBoxContainer
var _status:Label
var _capacity:Label
var _footer:Button
var _left:ScrollContainer
var _right:ScrollContainer
var _rows:Array[Button]=[]
var _preset:="standard"
var _content:VBoxContainer
var _header:Label
func _label(p:Node,t:String)->Label:
	var n:=Label.new()
	n.text=t
	n.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	n.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	p.add_child(n)
	return n
func _scroll(p:Node)->ScrollContainer:
	var n:=ScrollContainer.new()
	n.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	n.size_flags_vertical=Control.SIZE_EXPAND_FILL
	n.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	n.follow_focus=true
	p.add_child(n)
	return n
func _theme_for(preset:String)->Theme:
	var t:=Theme.new()
	t.default_font_size=19 if preset=="large_text" else 16
	var edge:=Color("#f3e6c5") if preset=="high_contrast" else Color("#8c7150")
	for type in ["Button","OptionButton","PanelContainer","LineEdit"]:
		for state in (["panel"] if type=="PanelContainer" else ["normal","hover","pressed","disabled","focus"]):
			var b:=StyleBoxFlat.new()
			b.bg_color=Color.TRANSPARENT if state=="focus" else (Color("#503b2b") if state in ["hover","pressed"] else Color("#211b18"))
			b.border_color=edge
			b.set_border_width_all(2 if state=="focus" else 1)
			for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]: b.set_content_margin(side,5)
			t.set_stylebox(state,type,b)
		t.set_color("font_color",type,Color("#f5eddb"))
	t.set_color("font_color","Label",Color("#f5eddb"))
	t.set_constant("separation","VBoxContainer",4)
	t.set_constant("separation","HBoxContainer",8)
	return t
func _ready()->void:
	theme=_theme_for(_preset)
	_content=VBoxContainer.new()
	add_child(_content)
	_header=_label(_content,"MERCADER · GALERÍA SIN TRANSACCIONES")
	var bar:=HBoxContainer.new()
	_content.add_child(bar)
	_mode=OptionButton.new()
	for t in LABELS: _mode.add_item(t)
	_mode.item_selected.connect(func(i:int): choose(i,_slot,_search.text))
	bar.add_child(_mode)
	_category=OptionButton.new()
	_category.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	for t in UX.SLOT_LABELS: _category.add_item(t)
	_category.item_selected.connect(func(i:int): choose(_action,i,_search.text))
	bar.add_child(_category)
	_search=LineEdit.new()
	_search.placeholder_text="Buscar pieza"
	_search.max_length=128
	_search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_search.text_changed.connect(func(s:String): choose(_action,_slot,s))
	bar.add_child(_search)
	_status=_label(_content,"Ofertas")
	var columns:=HBoxContainer.new()
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	_content.add_child(columns)
	_left=_scroll(columns)
	_left.size_flags_stretch_ratio=1.4
	_list=VBoxContainer.new()
	_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_left.add_child(_list)
	_right=_scroll(columns)
	_detail=VBoxContainer.new()
	_detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_right.add_child(_detail)
	var footer:=HBoxContainer.new()
	_content.add_child(footer)
	_capacity=_label(footer,"Mochila")
	_footer=Button.new()
	_footer.text="Sólo vista previa"
	_footer.disabled=true
	footer.add_child(_footer)
	var sample:=fixture()
	configure(sample.model,sample.extras,sample.comparisons)
func fixture()->Dictionary:
	var offers:Array=[]
	var extras:Dictionary={}
	var comps:Dictionary={}
	for action in ACTIONS:
		var count:=21 if action=="buy" else (60 if action=="sell" else 7)
		for i in range(count):
			var id:="fixture/"+action+"/"+str(i)
			var slot:String=UX.SLOT_IDS[1+i%7]
			var rarity:String=["Común","Poco común","Épico","Legendario","Mítico"][i%5]
			offers.append({"id":id,"itemId":id+"/item","action":action,"name":"Pieza de muestra %02d — %s de los antiguos talleres"%[i+1,slot],"slot":slot,"price":100+13*i,"stock":1,"expiresAt":99999,"protected":action=="sell" and i%9==0,"description":"Descripción de ejemplo; no corresponde a una pieza real."})
			extras[id]={"rarity":rarity,"compatibility":"Compatible (ejemplo)" if i%3!=0 else "No compatible (ejemplo)"}
			comps[id]={"available":true,"current":"Equipo ilustrativo","metrics":[{"name":"DPS","old":100,"new":105+i},{"name":"Vida","old":500,"new":475},{"name":"Resistencia","old":20,"new":20},{"name":"Armadura","old":30,"new":34}]}
	return {"model":{"characterId":"fixture","merchantId":"fixture","currency":"oro","revision":0,"balance":1000,"freeSlots":0,"fixture":true,"receipts":[],"offers":offers},"extras":extras,"comparisons":comps}
func configure(model:Dictionary,extras:Dictionary,comparisons:Dictionary)->bool:
	if not Trade.valid(model) or model.offers.size()>UX.MAX_OFFERS or _list==null: return false
	for action in ACTIONS:
		if UX.filter_offers(model,action).is_empty(): return false
	for row in model.offers:
		var ex:Variant=extras.get(row.id,{})
		if not ex is Dictionary: return false
		for k in ["rarity","compatibility"]:
			if ex.has(k) and (not ex[k] is String or ex[k].length()>120 or ex[k].contains("\n")): return false
	_model=model.duplicate(true)
	_extras=extras.duplicate(true)
	_comparisons=comparisons.duplicate(true)
	_refresh()
	return true
func preset(id:String)->bool:
	if id not in ["standard","high_contrast","large_text"]: return false
	_preset=id
	theme=_theme_for(id)
	return true
func choose(action:int,slot:int,query:String="")->bool:
	if action<0 or action>=3 or slot<0 or slot>=8 or query.length()>128: return false
	_action=action
	_slot=slot
	_mode.select(action)
	_category.select(slot)
	if _search.text!=query: _search.set_text(query)
	_refresh()
	return true
func _empty(n:Node)->void:
	for c in n.get_children(): c.free()
func _refresh()->void:
	var result:=UX.filter_offers(_model,ACTIONS[_action],UX.SLOT_IDS[_slot],_search.text)
	if result.is_empty(): return
	_empty(_list)
	_rows.clear()
	var found:=false
	for row in result.rows:
		var b:=Button.new()
		b.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.icon=_art.icon(row.slot)
		b.add_theme_constant_override("icon_max_width",32)
		b.text="%d %s · %s"%[row.price,result.currency,row.name]
		b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		b.tooltip_text=row.name+"\n"+str(row.price)+" "+result.currency
		b.toggle_mode=true
		b.set_meta("id",row.id)
		b.set_pressed_no_signal(row.id==_selection)
		b.pressed.connect(select.bind(row.id))
		_list.add_child(b)
		_rows.append(b)
		if row.id==_selection: found=true
	if not found: _selection=""
	if _rows.is_empty(): _label(_list,"Sin ofertas en esta categoría.")
	for i in range(8): _category.set_item_text(i,"%s (%d)"%[UX.SLOT_LABELS[i],result.counts[UX.SLOT_IDS[i]]])
	_status.text="%s · %d de %d · saldo %d %s"%[LABELS[_action],result.rows.size(),result.counts[UX.SLOT_IDS[_slot]],_model.balance,_model.currency]
	var bag:=UX.filter_offers(_model,"sell")
	var used:int=bag.rows.size()
	_capacity.text="Mochila %d/%d · %d libres"%[used,used+int(_model.freeSlots),_model.freeSlots]
	_show_detail()
func select(id:String)->bool:
	for b in _rows:
		if b.get_meta("id")==id:
			_selection=id
			for other in _rows: other.set_pressed_no_signal(other==b)
			_show_detail()
			return true
	return false
func _show_detail()->void:
	_empty(_detail)
	_label(_detail,"DETALLE Y COMPARACIÓN")
	_footer.text="Sólo vista previa"
	if _selection.is_empty():
		_label(_detail,"Elegí una pieza de la lista.")
		return
	for row in _model.offers:
		if row.id!=_selection: continue
		var ex:Dictionary=_extras.get(row.id,{})
		_label(_detail,row.name)
		_label(_detail,"%s · %s"%[row.slot,ex.get("rarity","Rareza no informada")])
		_label(_detail,str(ex.get("compatibility","Compatibilidad no informada")))
		_label(_detail,"%d %s · existencias %d"%[row.price,_model.currency,row.stock])
		if row.protected: _label(_detail,"PIEZA PROTEGIDA")
		_label(_detail,str(row.get("description","")))
		var comp:=UX.comparison(_comparisons.get(row.id,{}))
		if _model.fixture: _label(_detail,"Valores ilustrativos")
		if not comp.get("available",false):
			_label(_detail,str(comp.get("reason","Comparación no disponible")))
		else:
			_label(_detail,"Reemplaza: "+str(comp.current))
			for m in comp.rows:
				_label(_detail,"%s: %s → %s (%s)"%[m.name,m.oldText,m.newText,m.changeText])
		_footer.text="%s · %d %s (vista)"%[LABELS[_action],row.price,_model.currency]
		return
func inspection()->Dictionary:
	return {"offers":_rows.size(),"selection":_selection,"action":_action,"slot":_slot,"footerDisabled":_footer.disabled,"viewport":get_rect(),"left":_left.get_global_rect(),"right":_right.get_global_rect(),"footer":_footer.get_global_rect(),"outerScroll":false,"focusableRows":_rows.size(),"fixture":_model.get("fixture",false)}
