extends CanvasLayer
const Style=preload("res://scripts/ui/secondary_menu_style.gd")
const View=preload("res://scenes/workshop_redesign/workshop_view.tscn")
const Preview=preload("res://scripts/workshop_redesign/insert_preview.gd")
const Service=preload("res://scripts/ui/service_layout.gd")
const GemPage=preload("res://scripts/ui/jeweler_service_page.gd")
var inventory
var authority
var open_legacy:Callable
var open_inventory:Callable
var panel:PanelContainer
var view
var revision:=0
var preview
var _tabs:Array[Button]=[]
var _pages:Array[Control]=[]
var _active:=0
func _ready()->void:
	layer=6
	panel=Style.panel(self)
	panel.theme=Service.theme()
	var frame=VBoxContainer.new()
	panel.add_child(frame)
	var header=HBoxContainer.new()
	frame.add_child(header)
	var title:=Style.label(header,"Joyero del Refugio",Service.GOLD,24)
	title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	Style.button(header,"Cerrar · Esc",panel.hide)
	if open_inventory.is_valid():Style.button(header,"Volver al inventario",func():open_inventory.call())
	Style.button(header,"Taller avanzado",func():if open_legacy.is_valid():open_legacy.call())
	_tabs=Service.tabs(frame,["Engarzar","Combinar","Extraer","Añadir hueco"],_show_page)
	view=View.instantiate()
	frame.add_child(view)
	view.size_flags_vertical=Control.SIZE_EXPAND_FILL
	view.action_requested.connect(_request)
	_pages.append(view)
	for op in ["combine","remove","add"]:
		var page:=GemPage.new()
		page.authority=authority
		page.inventory=inventory
		page.operation=op
		page.size_flags_vertical=Control.SIZE_EXPAND_FILL
		frame.add_child(page)
		page.hide()
		_pages.append(page)
	panel.hide()
func refresh(error:String="")->void:
	revision+=1
	preview=Preview.new()
	var model:Dictionary=preview.capture(authority,inventory,revision)
	if model.is_empty():return
	if not error.is_empty():model.error=error
	view.refresh(model)
func _show_page(index:int)->void:
	_active=index
	Service.select_tab(_tabs,index)
	for i in _pages.size():_pages[i].visible=i==index
	if index==0:refresh()
	else:_pages[index].call("refresh")
func toggle()->void:
	if panel.visible:panel.hide();return
	panel.show()
	_show_page(_active)
func focus_gem(id:String)->void:
	_show_page(0)
	for i in view.gem_list.item_count:
		if view.gem_list.get_item_metadata(i)==id:
			view.gem_list.select(i)
			view._select_gem(i)
			return
func _request(req:Dictionary)->void:
	if not panel.visible or _active!=0 or req.get("revision")!=revision or req.get("type")!="insert":return
	var fresh=Preview.new()
	var model=fresh.capture(authority,inventory,revision)
	var allowed:=false
	if not model.is_empty():
		for row in fresh.targets(str(req.get("gemId",""))):
			if row.itemId==req.get("itemId") and row.index==req.get("index") and row.cost==req.get("cost"):
				allowed=true
				break
	if not allowed:refresh("La cotización cambió; revisá de nuevo.");return
	var result:Dictionary=authority.execute("insert",{"gemId":req.gemId,"itemId":req.itemId,"index":req.index})
	refresh("Gema engarzada." if not result.is_empty() else "No se pudo engarzar.")
