extends CanvasLayer
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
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
var confirm: Button
var _pending := {}
var _tabs: TabContainer
const ACTION_NAMES := {"add":"Añadir hueco","insert":"Insertar gema","remove":"Extraer gema","combine":"Combinar gemas",
	"star":"Mejorar estrella","enchant":"Encantar afijo","reforge":"Reforjar pieza","fabricate":"Fabricar pieza","salvage":"Reciclar pieza"}

func _ready() -> void:
	layer = 6
	panel = Style.panel(self)
	var stack := Style.stack(panel, "Taller de Edran", "T · cerrar", "Seleccioná equipo y una operación. Revisá la confirmación antes de gastar recursos.")
	wallet = Style.pin(stack, "", Style.ACCENT, 17)
	var columns := HBoxContainer.new()
	stack.add_child(columns)
	var equipment := Style.section(columns, "Tus piezas")
	pieces = Style.list(equipment, 2, 210, 205)
	pieces.item_selected.connect(func(_i): _cancel(); _inspect())
	details = Style.label(equipment, "", Style.MUTED)
	var work := Style.section(columns, "Operaciones")
	work.custom_minimum_size.x = 450
	_tabs = TabContainer.new()
	_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	work.add_child(_tabs)
	var gem_page := Style.tab(_tabs, "Gemas")
	Style.label(gem_page, "Engaste y combinación", Style.ACCENT)
	gems = Style.list(gem_page, 2, 135, 173)
	gems.select_mode = ItemList.SELECT_MULTI
	gems.multi_selected.connect(func(_i, _selected): _cancel())
	var socket_row := HBoxContainer.new()
	gem_page.add_child(socket_row)
	socket_index = _index(socket_row, "Hueco (desde 0)")
	var gem_actions := HBoxContainer.new()
	gem_page.add_child(gem_actions)
	_button(gem_actions, "Añadir hueco", "add")
	_button(gem_actions, "Insertar", "insert")
	_button(gem_actions, "Extraer", "remove")
	_button(gem_page, "Combinar 3 gemas iguales", "combine")
	Style.label(gem_page, "Elegí una gema para insertar, o tres del mismo tipo y rango para combinar.", Style.MUTED)
	var upgrade := Style.tab(_tabs, "Mejora")
	Style.label(upgrade, "Hasta cinco estrellas por pieza. Seleccioná la pieza de la izquierda.", Style.MUTED)
	_button(upgrade, "Estrella +1", "star")
	var magic := Style.tab(_tabs, "Afijos")
	Style.label(magic, "Encantamiento y reforja", Style.ACCENT)
	var enchant_row := HBoxContainer.new()
	magic.add_child(enchant_row)
	affix_index = _index(enchant_row, "Afijo (desde 0)")
	enchant_stat = OptionButton.new()
	enchant_stat.custom_minimum_size.y = 44
	enchant_stat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	magic.add_child(enchant_stat)
	_button(magic, "Encantar", "enchant")
	_button(magic, "Reforjar", "reforge")
	var craft := Style.tab(_tabs, "Fabricar")
	Style.label(craft, "Fabricación y reciclaje", Style.ACCENT)
	craft_slot = OptionButton.new()
	craft_slot.custom_minimum_size.y = 44
	for slot in ["arma","casco","pecho","guantes","botas","anillo","amuleto"]:
		craft_slot.add_item(slot)
	craft.add_child(craft_slot)
	_button(craft, "Fabricar", "fabricate")
	_button(craft, "Reciclar pieza seleccionada", "salvage")
	message = Style.label(work, "Elegí una operación para revisar su coste.", Style.MUTED)
	confirm = Style.button(work, "Confirmar operación", _confirm_operation)
	confirm.disabled = true
	for spin in [socket_index, affix_index]: spin.value_changed.connect(func(_value): _cancel())
	for option in [enchant_stat, craft_slot]: option.item_selected.connect(func(_i): _cancel())
	_tabs.tab_changed.connect(func(_i): _cancel())
	panel.visibility_changed.connect(_cancel)
	Style.focus_when_open(panel, pieces)
	panel.hide()
	authority.changed.connect(refresh)
	refresh()


func _index(parent: Control, caption: String) -> SpinBox:
	var caption_label := Style.label(parent, caption, Style.MUTED)
	caption_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	var spin := SpinBox.new()
	spin.min_value = 0
	spin.max_value = 9
	spin.step = 1
	spin.custom_minimum_size.y = 44
	parent.add_child(spin)
	return spin

func _button(parent: Control, caption: String, type: String) -> void:
	Style.button(parent, caption, _request.bind(type))

func toggle() -> bool:
	panel.visible = not panel.visible
	if panel.visible: refresh()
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
	_cancel()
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
		var caption: String = inventory.label_for(original)
		var parts := caption.split(" · ")
		var short := parts[0] + (" · " + parts[1] if parts.size() > 1 else "")
		var i := pieces.add_item(("Eq. · " if original.id in equipped else "") + short)
		Style.decorate(pieces, i, caption + (" · equipado" if original.id in equipped else ""))
		pieces.set_item_metadata(i, original.id)
		if original.id == selected: pieces.select(i)
	gems.clear()
	for gem in state.shop.loose:
		var i := gems.add_item("%s · R%d" % [gem.type,gem.rank])
		Style.decorate(gems, i, "%s · rango %d · %s" % [gem.type,gem.rank,gem.id])
		gems.set_item_metadata(i, gem.id)
		if gem.id in selected_gems: gems.select(i, false)
	_inspect()

func _inspect() -> void:
	var id := _selected_piece()
	var state: Dictionary = authority.snapshot()
	details.text = "Seleccioná una pieza para consultar sus estrellas, huecos y afijos."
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
		details.text = inventory.label_for(item.original) + "\nEstrellas: %d/5 · Huecos %d/%d: %s\nAfijos: %s\nPróxima estrella: %s" % [
			current.stars,item.sockets.size(),item.original.maxSockets,", ".join(sockets),", ".join(affixes),(_amounts(star_quote.get("cost",{})) if not star_quote.is_empty() else "no disponible")]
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

func _cancel() -> void:
	_pending = {}
	if confirm != null:
		confirm.disabled = true
		confirm.text = "Confirmar operación"
		Style.set_feedback(message, "Elegí una operación para revisar su coste.")

func _fields(type: String) -> Dictionary:
	if not ACTION_NAMES.has(type): return {}
	var fields := {"itemId":_selected_piece(),"method":"materials","index":int(socket_index.value)}
	match type:
		"combine":
			fields.gemIds = _selected_gems()
			if fields.gemIds.size() != 3: return {}
		"insert":
			var ids := _selected_gems()
			if ids.size() != 1: return {}
			fields.gemId = ids[0]
		"fabricate": fields.slot = craft_slot.get_item_text(craft_slot.selected)
		"enchant":
			if enchant_stat.selected < 0: return {}
			fields.index = int(affix_index.value)
			fields.stat = enchant_stat.get_item_text(enchant_stat.selected)
	if type not in ["combine", "fabricate"] and fields.itemId.is_empty(): return {}
	return fields

func _request(type: String) -> void:
	_cancel()
	var fields := _fields(type)
	if fields.is_empty():
		Style.set_feedback(message, "Seleccioná las piezas, gemas y opciones requeridas.", false, true)
		return
	var quote: Dictionary = authority.quote(type, fields)
	# La autoridad no cotiza insert/remove/combine. No inventar un precio ni
	# inferir elegibilidad: confirmar intención y dejar la validación al núcleo.
	if quote.is_empty() and type not in ["insert", "remove", "combine"]:
		Style.set_feedback(message, "Operación no disponible. Revisá requisitos y selección.", false, true)
		return
	if quote.has("affordable") and not quote.affordable:
		Style.set_feedback(message, "Recursos insuficientes · Coste: " + _amounts(quote.cost), false, true)
		return
	_pending = {"type":type, "fields":fields, "quote":quote}
	var price := "El núcleo validará el coste al confirmar; no hay cotización previa." if quote.is_empty() else "Coste: " + _amounts(quote.get("cost",{})) + (" · Ganancia: " + _amounts(quote.gain) if quote.has("gain") else "")
	var target := pieces.get_item_text(pieces.get_selected_items()[0]) if not fields.itemId.is_empty() else ""
	if type == "fabricate": target = fields.slot
	if type == "combine": target = "3 gemas seleccionadas"
	Style.set_feedback(message, "%s · %s\n%s" % [ACTION_NAMES[type],target,price])
	confirm.text = "Confirmar: " + ACTION_NAMES[type]
	confirm.disabled = false
	confirm.grab_focus()

func _confirm_operation() -> void:
	if _pending.is_empty(): return
	var request := _pending.duplicate(true)
	var fields := _fields(request.type)
	var quote: Dictionary = authority.quote(request.type,fields) if not fields.is_empty() else {}
	_cancel()
	if fields != request.fields or quote != request.quote:
		Style.set_feedback(message, "La selección o la cotización cambió. Volvé a elegir la operación.", false, true)
		return
	_action(request.type)

# Entrada directa preexistente para los tests de autoridad; ningún botón
# visible la invoca sin pasar por _request y _confirm_operation.
func _action(type: String) -> void:
	_cancel()
	var fields := _fields(type)
	if fields.is_empty():
		Style.set_feedback(message, "Selección incompleta.", false, true)
		return
	var quote: Dictionary = authority.quote(type,fields)
	var result: Dictionary = authority.execute(type,fields)
	if result.is_empty():
		Style.set_feedback(message, "Operación rechazada; no se gastó nada. Revisá selección, recursos y límites.", false, true)
		if quote.has("cost"): message.text += " Costo: " + _amounts(quote.cost)
		return
	Style.set_feedback(message, "Operación realizada · Costo: %s · Ganancia: %s" % [_amounts(result.cost),_amounts(result.gain)], true)
