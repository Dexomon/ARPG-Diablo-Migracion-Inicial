extends CanvasLayer
const Style=preload("res://scripts/ui/secondary_menu_style.gd")
const View=preload("res://scenes/inventory_redesign/inventory_view.tscn")
var inventory
var workshop
var compare_provider:Callable
var identity_provider:Callable
var inspect_selected:Callable
var open_gem:Callable
var open_legacy:Callable
var panel:PanelContainer
var bag_list:ItemList
var view
var status:Label
var revision:=0
func _ready()->void:
	layer=5
	panel=Style.panel(self)
	var frame=VBoxContainer.new()
	panel.add_child(frame)
	var header=HBoxContainer.new()
	frame.add_child(header)
	Style.button(header,"Cerrar · Esc",panel.hide)
	Style.button(header,"Volver al inventario",func():if open_legacy.is_valid():open_legacy.call())
	view=View.instantiate()
	frame.add_child(view)
	view.size_flags_vertical=Control.SIZE_EXPAND_FILL
	bag_list=view.bag
	view.action_requested.connect(_request)
	status=Style.label(frame,"",Style.MUTED,14)
	panel.hide()
func refresh()->void:
	if not panel.visible:return
	revision+=1
	if not view.refresh(view.capture(inventory,workshop,compare_provider,revision)):status.text="No se pudo actualizar el inventario."
func toggle()->void:
	if panel.visible:panel.hide();return
	panel.show()
	refresh()
func _request(req:Dictionary)->void:
	if not panel.visible or req.get("revision")!=revision:return
	var id:String=req.get("instanceId","")
	var ok:=false
	match req.get("action"):
		"equip": ok=inventory.equip(id)
		"unequip":
			for slot in inventory.equipment():
				if inventory.equipment()[slot].id==id:ok=inventory.unequip(slot);break
		"inspect_gem":
			if open_gem.is_valid():open_gem.call(id);return
	status.text="Equipo actualizado." if ok else "No se pudo realizar la acción."
	refresh()
