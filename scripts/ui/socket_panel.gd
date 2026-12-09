extends CanvasLayer
const Style=preload("res://scripts/ui/secondary_menu_style.gd")
const View=preload("res://scenes/workshop_redesign/workshop_view.tscn")
const Preview=preload("res://scripts/workshop_redesign/insert_preview.gd")
var inventory
var authority
var open_legacy:Callable
var open_inventory:Callable
var panel:PanelContainer
var view
var revision:=0
var preview
func _ready()->void:
	layer=6
	panel=Style.panel(self)
	var frame=VBoxContainer.new()
	panel.add_child(frame)
	var header=HBoxContainer.new()
	frame.add_child(header)
	Style.button(header,"Cerrar · Esc",panel.hide)
	if open_inventory.is_valid():Style.button(header,"Volver al inventario",func():open_inventory.call())
	Style.button(header,"Fabricación y otras mejoras",func():if open_legacy.is_valid():open_legacy.call())
	view=View.instantiate()
	frame.add_child(view)
	view.size_flags_vertical=Control.SIZE_EXPAND_FILL
	view.action_requested.connect(_request)
	panel.hide()
func refresh(error:String="")->void:
	revision+=1
	preview=Preview.new()
	var model:Dictionary=preview.capture(authority,inventory,revision)
	if model.is_empty():return
	if not error.is_empty():model.error=error
	view.refresh(model)
func toggle()->void:
	if panel.visible:panel.hide();return
	panel.show()
	refresh()
func focus_gem(id:String)->void:
	for i in view.gem_list.item_count:
		if view.gem_list.get_item_metadata(i)==id:
			view.gem_list.select(i)
			view._select_gem(i)
			return
func _request(req:Dictionary)->void:
	if not panel.visible or req.get("revision")!=revision or req.get("type")!="insert":return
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
