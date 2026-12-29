extends CanvasLayer
const Style=preload("res://scripts/ui/obsidian/menu.gd")
const Service=preload("res://scripts/ui/service_layout.gd")
const Symbols=preload("res://scripts/ui/obsidian/gear_art.gd")
const Tools = preload("res://scripts/integration_c/c126_stash_tools.gd")
var tools := Tools.new()
var favorite: Button
var _rows := {}
var _selected_id := ""
var _marked := false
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
	body.add_child(tools)
	tools.filters_changed.connect(_render)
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
	favorite = Style.button(footer,"Marcar favorito",_toggle_favorite)
	favorite.tooltip_text = "Protege contra venta, reciclaje, extracción, ascenso, transmutación y reforja."
	favorite.disabled = true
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
func refresh() -> void:
	_snapshot = authority.stash_snapshot()
	_rows.clear()
	if not _snapshot.is_empty():
		for side in ["bag", "stash"]:
			var rows := []
			for item in _snapshot[side]:
				var label: String = inventory.label_for(item)
				var info: String = inventory.details_for(item)
				var identity: Dictionary = authority.identity(item)
				var title: String = _symbols.item_title(item, identity, item.name)
				rows.append({"item":item, "label":label, "info":info,
					"title":Tools.normalized(title), "marked":authority.is_favorite(item.id),
					"key":Tools.normalized(" ".join([label, title, item.slot, info])),
					"icon":_symbols.item_icon(item, identity)})
			_rows[side] = rows
	_render()

func _render() -> void:
	_quote = {}
	_selected_id = ""
	action.disabled = true
	action.text = "Trasladar"
	favorite.disabled = true
	favorite.text = "Marcar favorito"
	message.text = ""
	details.text = "Seleccioná una pieza."
	bag_list.clear()
	stored_list.clear()
	if _snapshot.is_empty():
		panel.hide()
		return
	for side in ["stash", "bag"]:
		var list: ItemList = stored_list if side == "stash" else bag_list
		for row in tools.project(_rows[side]):
			var i := list.add_item(("★ " if row.marked else "") + row.label, row.icon)
			list.set_item_metadata(i, row.item.id)
			list.set_item_tooltip(i, row.info)
	capacity_label.text = "Alijo %d/%d · Mochila %d/%d" % [
		_snapshot.stash.size(), _snapshot.capacity, _snapshot.bag.size(), _snapshot.bagCapacity]
	if stored_list.item_count != _snapshot.stash.size() or bag_list.item_count != _snapshot.bag.size():
		capacity_label.text += "   |   Visibles %d y %d" % [stored_list.item_count, bag_list.item_count]
	if stored_list.item_count + bag_list.item_count == 0:
		details.text = "Sin coincidencias. Probá Limpiar." if _snapshot.stash.size() + _snapshot.bag.size() else "Ambos espacios están vacíos."

func _toggle_favorite() -> void:
	if not panel.visible or favorite.disabled or _selected_id.is_empty(): return
	var id := _selected_id
	var fresh: Dictionary = authority.stash_snapshot()
	if fresh.is_empty() or fresh.characterId != _snapshot.characterId or fresh.revision != _snapshot.revision or authority.is_favorite(id) != _marked:
		refresh()
		message.text = "La selección cambió."
		return
	# set_favorite emits changed synchronously. Capture the intent before refreshing.
	var mark := not _marked
	if authority.set_favorite(id, mark):
		message.text = "Favorito protegido." if mark else "Protección retirada."
	else:
		refresh()
		message.text = "No se pudo cambiar la protección."

func _select(from:String,index:int)->void:
	var source:=stored_list if from=="stash" else bag_list
	var other:=bag_list if from=="stash" else stored_list
	if not panel.visible or index < 0 or index >= source.item_count: return
	other.deselect_all()
	_quote=authority.stash_quote(str(source.get_item_metadata(index)),from,_snapshot.revision)
	_selected_id = str(source.get_item_metadata(index))
	_marked = authority.is_favorite(_selected_id)
	favorite.disabled = _quote.get("reason","") not in ["ok","bag_full","stash_full"]
	favorite.text = "Quitar favorito" if _marked else "Marcar favorito"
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
	if not ok: refresh()
	message.text="Pieza trasladada." if ok else "Operación rechazada. No se modificaron tus objetos."
