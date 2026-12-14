extends CanvasLayer
const Inspection = preload("res://scripts/integration/item_inspection.gd")
const Symbols=preload("res://scripts/ui/obsidian/gear_art.gd")
var _symbols=Symbols.new()
const Style = preload("res://scripts/ui/obsidian/menu.gd")
var authority
var inventory
var panel: PanelContainer
var pieces: ItemList
var gems: ItemList
var socket_index: OptionButton
var affix_index: OptionButton
var enchant_stat: OptionButton
var craft_slot: OptionButton
var wallet: Label
var _wallet_icons:Dictionary={}
var _wallet_values:Dictionary={}
var _catalyst_icons:Dictionary={}
var _catalyst_values:Dictionary={}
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
	var stack := Style.stack(panel, "Taller de Edran", "T · cerrar", "Elegí una pieza, una operación y revisá el coste.")
	wallet = Style.pin(stack, "", Style.ACCENT, 14)
	var resources:=HBoxContainer.new()
	stack.get_parent().get_parent().add_child(resources)
	stack.get_parent().get_parent().move_child(resources,wallet.get_index()+1)
	for key in ["gold","dust","metal","essence","shards"]:
		var cell:=HBoxContainer.new()
		cell.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		resources.add_child(cell)
		var pic:=TextureRect.new()
		pic.texture=_symbols.resource_icon(key)
		pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size=Vector2(26,26)
		cell.add_child(pic)
		_wallet_icons[key]=pic
		var amount:=Style.label(cell,"",Style.INK,14)
		amount.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		_wallet_values[key]=amount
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
	var catalysts:=HBoxContainer.new()
	gem_page.add_child(catalysts)
	for key in ["weapon","armor","jewelry","universal"]:
		var cell:=HBoxContainer.new()
		cell.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		catalysts.add_child(cell)
		var pic:=TextureRect.new()
		pic.texture=_symbols.resource_icon(key)
		pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.custom_minimum_size=Vector2(24,24)
		cell.add_child(pic)
		_catalyst_icons[key]=pic
		var amount:=Style.label(cell,"",Style.INK,13)
		_catalyst_values[key]=amount
	gems = Style.list(gem_page, 2, 135, 173)
	gems.select_mode = ItemList.SELECT_MULTI
	gems.multi_selected.connect(func(_i, _selected): _cancel())
	var socket_row := HBoxContainer.new()
	gem_page.add_child(socket_row)
	socket_index = _index(socket_row, "Engarce")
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
	affix_index = _index(enchant_row, "Atributo")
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
	# Keep the quotation and confirmation visible even when the operation list scrolls.
	var footer:=HBoxContainer.new()
	stack.get_parent().get_parent().add_child(footer)
	message = Style.label(footer,"Elegí una operación para revisar su coste.",Style.MUTED,14)
	message.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	confirm=Style.button(footer,"Confirmar operación",_confirm_operation)
	Style.Jade.action(confirm)
	confirm.size_flags_horizontal=Control.SIZE_SHRINK_END
	confirm.disabled = true
	for option in [socket_index, affix_index]: option.item_selected.connect(func(_value): _cancel())
	for option in [enchant_stat, craft_slot]: option.item_selected.connect(func(_i): _cancel())
	_tabs.tab_changed.connect(func(_i): _cancel())
	panel.visibility_changed.connect(_cancel)
	Style.focus_when_open(panel, pieces)
	panel.hide()
	authority.changed.connect(_refresh_if_visible)
	refresh()


func _index(parent: Control, caption: String) -> OptionButton:
	var label:=Style.label(parent,caption,Style.MUTED)
	label.autowrap_mode=TextServer.AUTOWRAP_OFF
	label.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	var option:=OptionButton.new()
	option.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	option.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	option.custom_minimum_size.y=44
	option.clip_text=true
	option.add_theme_constant_override("icon_max_width",26)
	parent.add_child(option)
	return option

func _choice(option:OptionButton)->int:
	return option.get_item_id(option.selected) if option.selected>=0 and not option.disabled else -1

func _button(parent: Control, caption: String, type: String) -> void:
	Style.button(parent, caption, _request.bind(type))

func show_affixes() -> void:
	if is_instance_valid(_tabs): _tabs.current_tab=2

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

func _refresh_if_visible() -> void:
	if is_instance_valid(panel) and panel.visible: refresh()

func refresh() -> void:
	_cancel()
	var selected := _selected_piece()
	var selected_gems := _selected_gems()
	var state: Dictionary = authority.snapshot()
	if state.is_empty(): return
	var equipped: Array = inventory.equipment().values().map(func(item): return item.id)
	var w: Dictionary = state.shop.wallet
	var stock: Dictionary = state.economy.stock
	wallet.text = "Materiales del taller"
	var currency_names:Dictionary={"gold":"Oro","dust":"Polvo","metal":"Metal","essence":"Esencia","shards":"Fragmentos"}
	for key in _wallet_values:
		var value:int=w[key] if key in ["gold","dust"] else stock[key]
		_wallet_values[key].text=str(value)
		_wallet_values[key].tooltip_text="%s: %d"%[currency_names[key],value]
		_wallet_values[key].mouse_filter=Control.MOUSE_FILTER_PASS
		_wallet_icons[key].tooltip_text=currency_names[key]
	var catalyst_names:Dictionary={"weapon":"Catalizador de arma","armor":"Catalizador de armadura","jewelry":"Catalizador de joyería","universal":"Catalizador universal"}
	for key in _catalyst_values:
		var value:int=w.get(key,0)
		_catalyst_values[key].text=str(value)
		_catalyst_values[key].tooltip_text="%s: %d"%[catalyst_names[key],value]
		_catalyst_values[key].mouse_filter=Control.MOUSE_FILTER_PASS
		_catalyst_icons[key].tooltip_text=catalyst_names[key]
	pieces.clear()
	for item in state.shop.items:
		var original: Dictionary = item.original
		if inventory.is_stashed(original.id):continue
		var identity:Dictionary=authority.identity(original)
		var caption: String = _symbols.item_title(original,identity,inventory.label_for(original))
		if identity.get("unique") is Dictionary: caption+=" · "+inventory.label_for(original)
		var parts := caption.split(" · ")
		var short := parts[0] + (" · " + parts[1] if parts.size() > 1 else "")
		var i := pieces.add_item(("✓ " if original.id in equipped else "") + short,_symbols.item_icon(original,identity))
		pieces.fixed_icon_size=Vector2i(34,34)
		Style.decorate(pieces, i, caption + (" · equipado" if original.id in equipped else ""))
		pieces.set_item_metadata(i, original.id)
		if original.id == selected: pieces.select(i)
	gems.clear()
	for gem in state.shop.loose:
		gems.fixed_icon_size=Vector2i(30,30)
		var i := gems.add_item("%s · R%d" % [gem.type.capitalize(),gem.rank],_symbols.gem_icon(gem))
		Style.decorate(gems, i, "%s · rango %d · %s" % [gem.type,gem.rank,gem.id])
		gems.set_item_metadata(i, gem.id)
		if gem.id in selected_gems: gems.select(i, false)
	_inspect()

func _inspect() -> void:
	var id := _selected_piece()
	var state: Dictionary = authority.snapshot()
	details.text = "Seleccioná una pieza para consultar sus estrellas, huecos y afijos."
	enchant_stat.clear()
	socket_index.clear()
	affix_index.clear()
	socket_index.disabled=true
	affix_index.disabled=true
	if id.is_empty(): return
	for item in state.shop.items:
		if item.original.id != id: continue
		var current: Dictionary = authority.inspect(id)
		if current.is_empty(): return
		for i in item.sockets.size():
			var g:Variant=item.sockets[i]
			socket_index.add_item("%d · %s"%[i+1,"Vacío" if g==null else "%s R%d"%[g.type.capitalize(),g.rank]],i)
			if g!=null: socket_index.set_item_icon(i,_symbols.gem_icon(g))
		socket_index.disabled=item.sockets.is_empty()
		if not socket_index.disabled: socket_index.select(0)
		for i in current.piece.affixes.size():
			var a:Dictionary=current.piece.affixes[i]
			affix_index.add_item("%s · %s"%[Inspection.NAMES.get(a.stat,a.stat),_affix_amount(a)],i)
		affix_index.disabled=current.piece.affixes.is_empty() or current.locked!=null
		if current.locked!=null: affix_index.select(int(current.locked))
		elif not current.piece.affixes.is_empty(): affix_index.select(0)
		var star_quote: Dictionary = authority.quote("star", {"itemId":id})
		details.text = "%s\nEstrellas: %d/5 · Engarces %d/%d\nPróxima estrella: %s"%[inventory.label_for(item.original),current.stars,item.sockets.size(),item.original.maxSockets,_amounts(star_quote.get("cost",{})) if not star_quote.is_empty() else "no disponible"]
		details.tooltip_text=inventory.details_for(item.original)
		details.mouse_filter=Control.MOUSE_FILTER_PASS
		for stat in authority.enchant_options(id):
			enchant_stat.add_item(Inspection.NAMES.get(stat,stat))
			enchant_stat.set_item_metadata(enchant_stat.item_count-1,stat)
		return

func _affix_amount(affix:Dictionary)->String:
	return "%+.1f%%"%(affix.value*100) if affix.stat in Inspection.FRACTIONS else "%+.2f"%affix.value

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
	var fields := {"itemId":_selected_piece(),"method":"materials","index":maxi(0,_choice(socket_index))}
	match type:
		"combine":
			fields.gemIds = _selected_gems()
			if fields.gemIds.size() != 3: return {}
		"insert":
			var ids := _selected_gems()
			if ids.size() != 1 or _choice(socket_index)<0: return {}
			fields.gemId = ids[0]
		"remove":
			if _choice(socket_index)<0: return {}
		"fabricate": fields.slot = craft_slot.get_item_text(craft_slot.selected)
		"enchant":
			if enchant_stat.selected < 0 or affix_index.selected<0: return {}
			fields.index = affix_index.get_item_id(affix_index.selected) if affix_index.selected>=0 else -1
			fields.stat = enchant_stat.get_item_metadata(enchant_stat.selected)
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
