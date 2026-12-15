extends CanvasLayer
const Style=preload("res://scripts/ui/obsidian/menu.gd")
const Service=preload("res://scripts/ui/service_layout.gd")
const Symbols=preload("res://scripts/ui/obsidian/gear_art.gd")
var authority
var inventory
var panel:PanelContainer
var bag_list:ItemList
var stored_list:ItemList
var details:Label
var capacity_label:Label
var message:Label
var action:Button
var _quote:Dictionary={}
var _snapshot:Dictionary={}
var _symbols=Symbols.new()
func _ready()->void:
	layer=6
	panel=Style.panel(self)
	panel.theme=Service.theme()
	var body:=Style.stack(panel,"Alijo del Refugio","Esc · cerrar","Alijo personal · conserva gemas, mejoras y afijos")
	capacity_label=Style.pin(body,"",Style.ACCENT,18)
	var cols:=HBoxContainer.new()
	body.add_child(cols)
	var left:=Style.section(cols,"Alijo")
	stored_list=Style.list(left,1,380)
	Service.grid(stored_list,5,82)
	stored_list.item_selected.connect(func(i):_select("stash",i))
	var right:=Style.section(cols,"Mochila")
	bag_list=Style.list(right,1,380)
	Service.grid(bag_list,4,90)
	bag_list.item_selected.connect(func(i):_select("bag",i))
	details=Style.label(body,"Seleccioná una pieza.")
	var footer:=HBoxContainer.new()
	body.get_parent().get_parent().add_child(footer)
	message=Style.label(footer,"",Style.MUTED,14)
	message.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	action=Style.button(footer,"Trasladar",_commit)
	Style.Jade.action(action)
	action.disabled=true
	authority.changed.connect(_on_changed)
	Style.focus_when_open(panel,stored_list)
	panel.hide()
func _on_changed()->void:
	if panel.visible:refresh()
func toggle()->void:
	if panel.visible:panel.hide();return
	if authority.stash_snapshot().is_empty():return
	panel.show()
	refresh()
func refresh()->void:
	_snapshot=authority.stash_snapshot()
	_quote.clear()
	action.disabled=true
	action.text="Trasladar"
	bag_list.clear()
	stored_list.clear()
	details.text="Seleccioná una pieza."
	if _snapshot.is_empty():panel.hide();return
	capacity_label.text="Alijo %d/%d · Mochila %d/%d"%[_snapshot.stash.size(),_snapshot.capacity,_snapshot.bag.size(),_snapshot.bagCapacity]
	for pair in [[stored_list,_snapshot.stash],[bag_list,_snapshot.bag]]:
		var list:ItemList=pair[0]
		for item in pair[1]:
			var name:String=inventory.label_for(item)
			var i:=list.add_item(("★ " if authority.is_favorite(item.id) else "")+name,_symbols.item_icon(item,authority.identity(item)))
			list.set_item_metadata(i,item.id)
			list.set_item_tooltip(i,inventory.details_for(item))
func _select(from:String,index:int)->void:
	var source:=stored_list if from=="stash" else bag_list
	var other:=bag_list if from=="stash" else stored_list
	other.deselect_all()
	_quote=authority.stash_quote(str(source.get_item_metadata(index)),from,_snapshot.revision)
	details.text=source.get_item_tooltip(index)
	action.text="Retirar a mochila" if from=="stash" else "Guardar en alijo"
	action.disabled=not _quote.get("allowed",false)
	message.text={"bag_full":"Mochila llena.","stash_full":"Alijo lleno.","stale":"La selección cambió.","refuge_required":"Acercate al alijo."}.get(_quote.get("reason","invalid"),"")
func _commit()->void:
	if not panel.visible or action.disabled:return
	var pending:=_quote.duplicate(true)
	_quote.clear()
	action.disabled=true
	var ok:bool=authority.stash_execute(pending)
	refresh()
	message.text="Pieza trasladada." if ok else "Operación rechazada; no se modificaron tus objetos."
