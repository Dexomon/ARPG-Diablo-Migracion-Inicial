extends CanvasLayer
var authority
var inventory
var panel: PanelContainer
var pieces: ItemList
var gems: ItemList
var socket_index: SpinBox
var affix_index: SpinBox
var enchant_stat: OptionButton
var craft_slot: OptionButton
var wallet: Label
var details: Label
var message: Label

func _ready() -> void:
	layer = 6
	panel = PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	panel.offset_left = -540
	panel.offset_right = -12
	panel.offset_top = -320
	panel.offset_bottom = 320
	var scroller := ScrollContainer.new()
	panel.add_child(scroller)
	var stack := VBoxContainer.new()
	scroller.add_child(stack)
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var title := Label.new()
	title.text = "Taller de Edran · T cerrar"
	title.add_theme_font_size_override("font_size", 20)
	stack.add_child(title)
	wallet = Label.new()
	stack.add_child(wallet)
	pieces = ItemList.new()
	pieces.custom_minimum_size = Vector2(490, 100)
	pieces.item_selected.connect(func(_i): _inspect())
	stack.add_child(pieces)
	details = Label.new()
	details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(details)
	gems = ItemList.new()
	gems.select_mode = ItemList.SELECT_MULTI
	gems.custom_minimum_size = Vector2(490, 80)
	stack.add_child(gems)
	var socket_row := HBoxContainer.new()
	stack.add_child(socket_row)
	socket_index = _index(socket_row, "Hueco (desde 0)")
	_button(socket_row, "Añadir hueco", "add")
	_button(socket_row, "Insertar", "insert")
	_button(socket_row, "Extraer", "remove")
	var gem_row := HBoxContainer.new()
	stack.add_child(gem_row)
	_button(gem_row, "Combinar 3 gemas", "combine")
	_button(gem_row, "Estrella +1", "star")
	_button(gem_row, "Reforjar", "reforge")
	var enchant_row := HBoxContainer.new()
	stack.add_child(enchant_row)
	affix_index = _index(enchant_row, "Afijo (desde 0)")
	enchant_stat = OptionButton.new()
	enchant_row.add_child(enchant_stat)
	_button(enchant_row, "Encantar", "enchant")
	var craft_row := HBoxContainer.new()
	stack.add_child(craft_row)
	craft_slot = OptionButton.new()
	for slot in ["arma","casco","pecho","guantes","botas","anillo","amuleto"]:
		craft_slot.add_item(slot)
	craft_row.add_child(craft_slot)
	_button(craft_row, "Fabricar", "fabricate")
	_button(craft_row, "Reciclar pieza seleccionada", "salvage")
	message = Label.new()
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.text = "Recursos virtuales de prueba · El combate no se pausa."
	stack.add_child(message)
	panel.hide()
	authority.changed.connect(refresh)
	refresh()

func _index(parent: Control, caption: String) -> SpinBox:
	var label := Label.new()
	label.text = caption
	parent.add_child(label)
	var spin := SpinBox.new()
	spin.min_value = 0
	spin.max_value = 9
	spin.step = 1
	parent.add_child(spin)
	return spin

func _button(parent: Control, caption: String, type: String) -> void:
	var button := Button.new()
	button.text = caption
	button.pressed.connect(func(): _action(type))
	parent.add_child(button)

func toggle() -> bool:
	panel.visible = not panel.visible
	return panel.visible

func _selected_piece() -> String:
	var selected := pieces.get_selected_items()
	return str(pieces.get_item_metadata(selected[0])) if selected.size() == 1 else ""

func _selected_gems() -> Array:
	var ids: Array = []
	for i in gems.get_selected_items():
		ids.append(gems.get_item_metadata(i))
	return ids

func refresh() -> void:
	var selected := _selected_piece()
	var selected_gems := _selected_gems()
	var state: Dictionary = authority.snapshot()
	if state.is_empty(): return
	var equipped: Array = inventory.equipment().values().map(func(item): return item.id)
	var w: Dictionary = state.shop.wallet
	var stock: Dictionary = state.economy.stock
	wallet.text = "Oro taller: %d · Polvo: %d · Metal: %d · Esencia: %d · Fragmentos: %d" % [
		w.gold, w.dust, stock.metal, stock.essence, stock.shards]
	pieces.clear()
	for item in state.shop.items:
		var original: Dictionary = item.original
		var i := pieces.add_item(("EQUIPADO · " if original.id in equipped else "") + inventory.label_for(original))
		pieces.set_item_metadata(i, original.id)
		if original.id == selected: pieces.select(i)
	gems.clear()
	for gem in state.shop.loose:
		var i := gems.add_item("%s · rango %d · %s" % [gem.type,gem.rank,gem.id])
		gems.set_item_metadata(i, gem.id)
		if gem.id in selected_gems: gems.select(i, false)
	_inspect()

func _inspect() -> void:
	var id := _selected_piece()
	var state: Dictionary = authority.snapshot()
	details.text = "Seleccioná una pieza y una gema; para combinar elegí tres iguales."
	enchant_stat.clear()
	if id.is_empty(): return
	for item in state.shop.items:
		if item.original.id != id: continue
		var current: Dictionary = authority.inspect(id)
		if current.is_empty(): return
		var sockets: Array = []
		for g in item.sockets:
			sockets.append("vacío" if g == null else "%s R%d" % [g.type,g.rank])
		var affixes: Array = current.piece.affixes.map(func(a): return "%s %.2f" % [a.stat,a.value])
		var star_quote: Dictionary = authority.quote("star", {"itemId":id})
		details.text = "Estrellas: %d/5 · Huecos %d/%d: %s\nAfijos: %s\nPróxima estrella: %s" % [
			current.stars,item.sockets.size(),item.original.maxSockets,", ".join(sockets),", ".join(affixes),_amounts(star_quote.get("cost",{}))]
		socket_index.max_value = maxi(0,item.sockets.size()-1)
		affix_index.max_value = maxi(0,affixes.size()-1)
		if current.locked != null: affix_index.value = current.locked
		for stat in authority.enchant_options(id): enchant_stat.add_item(stat)
		return

func _amounts(amounts: Dictionary) -> String:
	var parts: Array = []
	for key in amounts:
		parts.append("%s %d" % [key,amounts[key]])
	return ", ".join(parts) if not parts.is_empty() else "sin cargo"

func _action(type: String) -> void:
	var fields := {"itemId":_selected_piece(),"method":"materials","index":int(socket_index.value)}
	match type:
		"combine": fields.gemIds = _selected_gems()
		"insert":
			var ids := _selected_gems()
			if ids.size() != 1:
				message.text = "Seleccioná exactamente una gema."
				return
			fields.gemId = ids[0]
		"fabricate": fields.slot = craft_slot.get_item_text(craft_slot.selected)
		"enchant":
			if enchant_stat.selected < 0: return
			fields.index = int(affix_index.value)
			fields.stat = enchant_stat.get_item_text(enchant_stat.selected)
	var quote: Dictionary = authority.quote(type,fields)
	var result: Dictionary = authority.execute(type,fields)
	if result.is_empty():
		message.text = "Operación rechazada; no se gastó nada. Revisá selección, recursos y límites."
		if quote.has("cost"): message.text += " Costo: " + _amounts(quote.cost)
		return
	message.text = "Operación realizada · Costo: %s · Ganancia: %s" % [_amounts(result.cost),_amounts(result.gain)]
