extends PanelContainer
## Normalized recipe display only. Never invokes quote, transact or execute.
const Access=preload("res://scripts/presentation_v2/accessibility_bridge/accessibility_profile.gd")
const Icons=preload("res://scripts/presentation_v2/item_icon_readability/readable_icons.gd")
const Catalog=preload("res://scripts/artisan_view_v2/recipe_catalog.gd")
const MODES=["Herrería","Joyería","Cocina"]
var _access:=Access.new()
var _icons:=Icons.new()
var _data:Dictionary={}
var _selected:=""
var _mode:="Herrería"
var _mode_input:OptionButton
var _search:LineEdit
var _list:ItemList
var _detail:VBoxContainer
var _scroll:ScrollContainer
var _footer:Button
var _status:Label
static func describe(row:Dictionary)->Dictionary:
	if not Catalog.valid(row) or row.artisan not in MODES or row.materials.size()>24 or row.name.length()>240 or row.description.length()>1000 or row.requirements.length()>400: return {}
	var materials:Array=[]
	var enough:=true
	for m in row.materials:
		var known:bool=m.get("owned")!=null
		var state:="unknown" if not known else ("enough" if m.owned>=m.required else "missing")
		enough=enough and state=="enough"
		materials.append({"name":m.name,"owned":m.get("owned"),"required":m.required,"state":state})
	var target:Variant=row.get("target")
	if target!=null and (not target is Dictionary or not target.get("label") is String or not target.get("equipped") is bool or not target.get("index") is int or target.index<0 or target.index>2): return {}
	var ready:bool=row.eligible and row.learned==true and enough
	return {"row":row.duplicate(true),"materials":materials,"requirementsConfirmed":row.eligible,"availabilityIllustrative":ready}
func _ready()->void:
	theme=_access.service_theme()
	var frame:=VBoxContainer.new()
	add_child(frame)
	var top:=HBoxContainer.new()
	frame.add_child(top)
	_mode_input=OptionButton.new()
	for mode in MODES: _mode_input.add_item(mode)
	top.add_child(_mode_input)
	_mode_input.item_selected.connect(func(i:int): choose(MODES[i]))
	_search=LineEdit.new()
	_search.placeholder_text="Buscar receta o material"
	_search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	top.add_child(_search)
	_search.text_changed.connect(func(_s:String): _refresh())
	var cols:=HBoxContainer.new()
	cols.size_flags_vertical=Control.SIZE_EXPAND_FILL
	frame.add_child(cols)
	_list=ItemList.new()
	_list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_list.fixed_icon_size=Vector2i(32,32)
	cols.add_child(_list)
	_list.item_selected.connect(func(i:int): select(String(_list.get_item_metadata(i))))
	_scroll=ScrollContainer.new()
	_scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus=true
	_scroll.focus_mode=Control.FOCUS_ALL
	cols.add_child(_scroll)
	_detail=VBoxContainer.new()
	_detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_scroll.add_child(_detail)
	_status=Label.new()
	_status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	frame.add_child(_status)
	_footer=Button.new()
	_footer.text="Confirmar · vista previa sin operación"
	_footer.disabled=true
	frame.add_child(_footer)
	_refresh()
func configure(model:Dictionary)->bool:
	if not is_node_ready() or model.get("confirmed")!=true or not model.get("fixture") is bool or not model.get("revision") is int or model.revision<0 or model.revision<_data.get("revision",-1) or not model.get("recipes") is Array or model.recipes.size()>128: return false
	if not model.get("error","") is String or model.get("error","").length()>400: return false
	var seen:Dictionary={}
	for r in model.recipes:
		if not r is Dictionary or describe(r).is_empty() or seen.has(r.id): return false
		seen[r.id]=true
	_data=model.duplicate(true)
	_refresh()
	return true
func preset(id:String)->bool:
	if not _access.preset(id): return false
	theme=_access.service_theme()
	if is_node_ready(): _refresh()
	return true
func choose(mode:String)->bool:
	if mode not in MODES: return false
	_mode=mode
	_mode_input.select(MODES.find(mode))
	_refresh()
	return true
func _refresh()->void:
	_list.clear()
	var found:=false
	for row in _data.get("recipes",[]):
		if row.artisan!=_mode: continue
		var text:String=row.name+" "+row.slot
		for m in row.materials: text+=" "+m.name
		if not _search.text.to_lower() in text.to_lower(): continue
		var icon:=_icons.icon("base_"+row.slot,"contrast" if _access.settings().highContrast else "standard",32)
		var idx:=_list.add_item(row.name,icon)
		_list.set_item_metadata(idx,row.id)
		if row.id==_selected:
			_list.select(idx)
			found=true
	if not found: _selected=""
	_paint()
func select(id:String)->bool:
	for i in range(_list.item_count):
		if _list.get_item_metadata(i)==id:
			_selected=id
			_list.select(i)
			_paint()
			return true
	return false
func _line(t:String)->void:
	var l:=Label.new()
	l.text=t
	l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_detail.add_child(l)
func _paint()->void:
	for n in _detail.get_children(): n.free()
	_status.text=str(_data.get("error",""))
	if _status.text.is_empty(): _status.text="Sólo lectura · "+("ejemplo" if _data.get("fixture",false) else "sin transacciones")
	_footer.disabled=true
	if _selected.is_empty():
		_line("Elegí una receta." if _list.item_count>0 else "No hay recetas en esta categoría.")
		return
	for row in _data.recipes:
		if row.id!=_selected: continue
		var d:=describe(row)
		_line(row.name)
		_line("Aprendida" if row.learned==true else ("Sin aprender" if row.learned==false else "Aprendizaje no confirmado"))
		_line(row.requirements)
		_line("Resultado aleatorio" if row.outcome=="random" else "Resultado fijo confirmado")
		_line(row.description)
		if row.has("target") and row.target!=null:
			_line(("EQUIPADO · " if row.target.equipped else "MOCHILA · ")+row.target.label+" · Hueco "+str(row.target.index+1))
		for m in d.materials:
			_line("%s: %s / %d · %s"%[m.name,str(m.owned) if m.owned!=null else "?",m.required,{"enough":"SUFICIENTE","missing":"FALTAN","unknown":"NO CONFIRMADO"}[m.state]])
		_line("Condiciones informadas cumplidas" if d.availabilityIllustrative else "Condiciones faltantes o desconocidas")
		return
func inspection()->Dictionary:
	return {"revision":_data.get("revision",-1),"selected":_selected,"rows":_list.item_count,"footerDisabled":_footer.disabled,"footer":_footer.get_global_rect(),"detail":_scroll.get_global_rect(),"rect":get_global_rect()}
func clear()->void:
	_data={}
	_selected=""
	_icons.clear()
	if is_node_ready(): _refresh()
