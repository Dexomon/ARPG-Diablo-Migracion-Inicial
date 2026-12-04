extends CanvasLayer
## Presentation only: all six operations use WorkshopAuthority.execute.
var authority
var inventory
var progression
var stat_provider: Callable
var panel: PanelContainer
var pieces: ItemList
var powers: ItemList
var family: OptionButton
var slot: OptionButton
var description: Label
var budget_label: Label
var status: Label
var funds: Label
var _pending := {}
var _buttons := {}
const FAMILIES := ["weapon","armor","jewelry"]
const STATUS := {"active":"activo","condition":"condición inactiva","budget":"sin presupuesto","class":"otra clase",
	"pieces":"faltan piezas","level":"nivel insuficiente","duplicate":"ya equipado"}

func _ready() -> void:
	layer = 8
	panel = PanelContainer.new()
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	panel.offset_left = -570
	panel.offset_right = -12
	panel.offset_top = -330
	panel.offset_bottom = 330
	var scroll := ScrollContainer.new()
	panel.add_child(scroll)
	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(stack)
	var title := Label.new()
	title.text = "Cubo de resonancias · C cerrar"
	title.add_theme_font_size_override("font_size",20)
	stack.add_child(title)
	funds = Label.new()
	stack.add_child(funds)
	budget_label = Label.new()
	budget_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(budget_label)
	pieces = ItemList.new()
	pieces.custom_minimum_size = Vector2(505,90)
	stack.add_child(pieces)
	pieces.item_selected.connect(func(_i): _selection_changed())
	description = Label.new()
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(description)
	var recipes := HBoxContainer.new()
	stack.add_child(recipes)
	_button(recipes,"Extraer","extract")
	_button(recipes,"Ascender","ascend")
	slot = OptionButton.new()
	for value in ["casco","pecho","guantes","botas","anillo","amuleto"]: slot.add_item(value)
	slot.item_selected.connect(func(_i): _selection_changed())
	recipes.add_child(slot)
	_button(recipes,"Transmutar","transmute")
	_button(recipes,"Destilar","distill")
	powers = ItemList.new()
	powers.custom_minimum_size = Vector2(505,160)
	powers.item_selected.connect(_power_selected)
	stack.add_child(powers)
	var assignment := HBoxContainer.new()
	stack.add_child(assignment)
	family = OptionButton.new()
	for value in FAMILIES: family.add_item(value)
	family.item_selected.connect(func(_i): _selection_changed())
	assignment.add_child(family)
	_button(assignment,"Asignar poder","assign")
	_button(assignment,"Liberar familia","clear")
	status = Label.new()
	status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(status)
	status.text = "Elegí una acción para cotizar; repetila para confirmar."
	panel.hide()
	authority.changed.connect(refresh)
	progression.changed.connect(func(_event): refresh())
	refresh()

func _button(parent: Control, label: String, type: String) -> void:
	var button := Button.new()
	button.text = label
	button.pressed.connect(_action.bind(type))
	_buttons[type] = button
	parent.add_child(button)

func toggle() -> bool:
	panel.visible = not panel.visible
	_pending = {}
	if panel.visible: refresh()
	return panel.visible

func _selected(list: ItemList) -> String:
	var chosen := list.get_selected_items()
	return str(list.get_item_metadata(chosen[0])) if chosen.size() == 1 else ""

func _append(list: ItemList, text: String, id: String, selected: String) -> void:
	var i := list.add_item(text)
	list.set_item_metadata(i,id)
	if id == selected: list.select(i)

func refresh() -> void:
	if pieces == null: return
	_pending = {}
	var state: Dictionary = authority.snapshot()
	if not state.has("cube"): return
	var item_id := _selected(pieces)
	var power_id := _selected(powers)
	var equipped: Dictionary = inventory.equipment()
	pieces.clear()
	for wrapper in state.shop.items:
		var item: Dictionary = wrapper.original
		var identity: Dictionary = authority.identity(item)
		var suffix := ""
		if identity.unique != null: suffix = " · " + identity.unique.name
		elif identity.set != null: suffix = " · " + identity.set.name
		var prefix := "EQUIPADO · " if equipped.has(item.slot) and equipped[item.slot].id == item.id else ""
		_append(pieces,prefix+inventory.label_for(item)+suffix,item.id,item_id)
	powers.clear()
	for power in authority.cube_catalog():
		var label := "%s · %s · %s · %d pts · %s" % [
			"Desbloqueado" if power.unlocked else "Bloqueado",power.name,power.family,power.cost,power.stat]
		_append(powers,label,power.id,power_id)
	var stock: Dictionary = state.economy.stock
	funds.text = "Oro %d · Metal %d · Esencia %d · Fragmentos %d" % [state.shop.wallet.gold,stock.metal,stock.essence,stock.shards]
	for type in _buttons: _buttons[type].disabled = not authority.cube_unlocked() and type != "clear"
	var assignments: Array = []
	for f in FAMILIES: assignments.append("%s: %s" % [f,str(state.cube.assigned[f]) if state.cube.assigned[f] != null else "vacío"])
	description.text = " · ".join(assignments)
	update_budget()

func update_budget() -> void:
	var result: Dictionary = stat_provider.call() if stat_provider.is_valid() else {}
	var resonance: Dictionary = result.get("resonance",{})
	budget_label.text = "Recetas: nivel 70 y Maestro." if not authority.cube_unlocked() else "Cubo habilitado. Retirá gemas y desequipá antes de consumir una pieza."
	if resonance.is_empty(): return
	budget_label.text += "\nPresupuesto conjunto: %d/%d · Cubo %d" % [resonance.spent,resonance.budget,resonance.cubeSpent]
	for group in resonance.gear.sets:
		budget_label.text += "\n%s: %d piezas" % [group.name,group.equipped]
		for bonus in group.bonuses:
			budget_label.text += " · %d=%s" % [bonus.pieces,STATUS.get(bonus.status,bonus.status)]
	for power in resonance.gear.powers.effects + resonance.effects:
		budget_label.text += "\n%s: %s" % [power.name,STATUS.get(power.status,power.status)]

func _power_selected(_i: int) -> void:
	_pending = {}
	var selected := _selected(powers)
	for power in authority.cube_catalog():
		if power.id != selected: continue
		family.select(FAMILIES.find(power.family))
		description.text = "%s · %s %.3f · %s · condición: %s" % [power.name,power.stat,power.value,power.family,str(power.condition)]
		return

func _selection_changed() -> void:
	_pending = {}
	var info: Dictionary = authority.inspect(_selected(pieces))
	if not info.is_empty():
		var identity: Dictionary = info.get("identity",{})
		if identity.get("unique") != null:
			var u: Dictionary = identity.unique
			description.text = "%s · %s %.3f · %d pts · condición: %s" % [u.name,u.stat,u.value,u.cost,str(u.condition)]
		elif identity.get("set") != null: description.text = "Conjunto: " + identity.set.name
		else: description.text = "Pieza sin poder único ni conjunto."

func _amounts(amounts: Dictionary) -> String:
	var parts: Array = []
	for key in amounts: parts.append("%s %d" % [key,amounts[key]])
	return ", ".join(parts) if not parts.is_empty() else "sin cargo"

func _action(type: String) -> void:
	var fields := {"itemId":_selected(pieces),"powerId":_selected(powers),
		"family":family.get_item_text(family.selected),"slot":slot.get_item_text(slot.selected)}
	var quote: Dictionary = authority.quote(type,fields)
	if quote.is_empty() or not quote.get("affordable",false):
		_pending = {}
		status.text = "Receta no disponible: revisá nivel, dificultad, pieza, familia y fondos."
		return
	var request := {"type":type,"fields":fields,"quote":quote}
	if _pending != request:
		_pending = request
		status.text = "%s: %s · Ganancia: %s. Repetí el botón para confirmar." % [type,_amounts(quote.cost),_amounts(quote.gain)]
		return
	_pending = {}
	var result: Dictionary = authority.execute(type,fields)
	status.text = "Operación rechazada: estado intacto." if result.is_empty() else "Confirmado · Costo: %s · Ganancia: %s" % [_amounts(result.cost),_amounts(result.gain)]
