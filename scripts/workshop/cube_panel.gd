extends CanvasLayer
const Symbols=preload("res://scripts/ui/obsidian/gear_art.gd")
var _symbols=Symbols.new()
const Style = preload("res://scripts/ui/obsidian/menu.gd")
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
var _effects: Label
var _sets: Label
var _assignments: Label
var _tabs: TabContainer
var _power_detail: Label
var _confirm:Button
const ACTION_NAMES := {"extract":"Extraer","ascend":"Ascender","transmute":"Transmutar","distill":"Destilar","assign":"Asignar poder","clear":"Liberar familia"}
const FAMILIES := ["weapon","armor","jewelry"]
const STATUS := {"active":"activo","condition":"condición inactiva","budget":"sin presupuesto","class":"otra clase",
	"pieces":"faltan piezas","level":"nivel insuficiente","duplicate":"ya equipado"}

func _ready() -> void:
	layer = 8
	panel = Style.panel(self)
	var stack := Style.stack(panel, "Cubo de resonancias", "C · cerrar", "Elegí un poder o una receta; revisá el coste antes de confirmar.")
	funds = Style.pin(stack, "", Style.ACCENT, 17)
	budget_label = Style.pin(stack, "", Style.INK)
	_tabs = TabContainer.new()
	stack.add_child(_tabs)
	var power_page := Style.tab(_tabs, "Poderes")
	var power_columns := HBoxContainer.new()
	power_page.add_child(power_columns)
	var power_left := Style.section(power_columns, "Catálogo de poderes")
	powers = Style.list(power_left, 2, 230, 217)
	powers.item_selected.connect(_power_selected)
	var power_right := Style.section(power_columns, "Poder seleccionado")
	power_right.custom_minimum_size.x = 330
	_power_detail = Style.label(power_right, "Seleccioná un poder.")
	family = OptionButton.new()
	family.custom_minimum_size.y = 44
	for value in FAMILIES: family.add_item(value)
	family.item_selected.connect(func(_i): _selection_changed(); _update_assign_button())
	power_right.add_child(family)
	_button(power_right,"Asignar poder","assign")
	_button(power_right,"Liberar familia","clear")
	_assignments = Style.label(power_right, "", Style.MUTED)
	var recipes := Style.tab(_tabs, "Recetas")
	var recipe_columns := HBoxContainer.new()
	recipes.add_child(recipe_columns)
	var recipe_left := Style.section(recipe_columns, "Piezas disponibles")
	pieces = Style.list(recipe_left, 2, 230, 217)
	pieces.item_selected.connect(func(_i): _selection_changed())
	var recipe_right := Style.section(recipe_columns, "Pieza y operación")
	recipe_right.custom_minimum_size.x = 330
	description = Style.label(recipe_right, "Seleccioná una pieza.")
	_button(recipe_right,"Extraer","extract")
	_button(recipe_right,"Ascender","ascend")
	slot = OptionButton.new()
	slot.custom_minimum_size.y = 44
	for value in ["casco","pecho","guantes","botas","anillo","amuleto"]: slot.add_item(value)
	slot.item_selected.connect(func(_i): _selection_changed())
	recipe_right.add_child(slot)
	_button(recipe_right,"Transmutar","transmute")
	_button(recipe_right,"Destilar","distill")
	var sets := Style.tab(_tabs, "Conjuntos")
	_sets = Style.label(sets, "", Style.MUTED)
	var state := Style.tab(_tabs, "Estado")
	_effects = Style.label(state, "", Style.MUTED)
	var footer:=HBoxContainer.new()
	stack.get_parent().get_parent().add_child(footer)
	status=Style.label(footer,"Elegí una acción para consultar el coste.",Style.MUTED,14)
	status.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_confirm=Style.button(footer,"Confirmar operación",_confirm_pending)
	Style.Jade.action(_confirm)
	_confirm.size_flags_horizontal=Control.SIZE_SHRINK_END
	_confirm.disabled=true
	_tabs.tab_changed.connect(func(_i): _clear_pending())
	panel.visibility_changed.connect(_clear_pending)
	Style.focus_when_open(panel, _tabs.get_tab_bar())
	panel.hide()
	authority.changed.connect(_refresh_if_visible)
	progression.changed.connect(func(_event): _refresh_if_visible())
	refresh()

func _button(parent: Control, label: String, type: String) -> void:
	var button := Style.button(parent, label, _action.bind(type))
	_buttons[type] = button

func _clear_pending() -> void:
	_pending = {}
	for type in _buttons: _buttons[type].text = ACTION_NAMES[type]
	if status != null: Style.set_feedback(status,"Elegí una acción para consultar el coste.")
	if _confirm!=null: _confirm.disabled=true; _confirm.text="Confirmar operación"

func toggle() -> bool:
	panel.visible = not panel.visible
	_pending = {}
	if panel.visible: refresh()
	return panel.visible

func _selected(list: ItemList) -> String:
	var chosen := list.get_selected_items()
	return str(list.get_item_metadata(chosen[0])) if chosen.size() == 1 else ""

func _append(list: ItemList, text: String, id: String, selected: String, icon:Texture2D=null) -> void:
	var i := list.add_item(text,icon)
	list.fixed_icon_size=Vector2i(30,30)
	list.set_item_metadata(i,id)
	Style.decorate(list, i, text)
	if id == selected: list.select(i)

func _refresh_if_visible() -> void:
	if is_instance_valid(panel) and panel.visible: refresh()

func refresh() -> void:
	if pieces == null: return
	_clear_pending()
	var state: Dictionary = authority.snapshot()
	if not state.has("cube"): return
	var item_id := _selected(pieces)
	var power_id := _selected(powers)
	var equipped: Dictionary = inventory.equipment()
	pieces.clear()
	for wrapper in state.shop.items:
		var item: Dictionary = wrapper.original
		if inventory.is_stashed(item.id):continue
		var identity: Dictionary = authority.identity(item)
		var suffix := ""
		if identity.unique != null: suffix = " · " + identity.unique.name
		elif identity.set != null: suffix = " · " + identity.set.name
		var prefix := "EQUIPADO · " if equipped.has(item.slot) and equipped[item.slot].id == item.id else ""
		var caption: String = inventory.label_for(item)
		var shown:String=_symbols.item_title(item,identity,caption)
		if identity.get("unique") is Dictionary: shown+=" · "+caption
		var parts := shown.split(" · ")
		_append(pieces,("Eq. · " if not prefix.is_empty() else "") + parts[0] + (" · " + parts[1] if parts.size() > 1 else ""),item.id,item_id,_symbols.item_icon(item,identity))
		pieces.set_item_tooltip(pieces.item_count-1, prefix+caption+suffix)
	powers.clear()
	for power in authority.cube_catalog():
		var label := "%s · %s" % [power.name,"Disponible" if power.unlocked else "Bloqueado"]
		_append(powers,label,power.id,power_id,_symbols.power_icon(power.id))
		powers.set_item_tooltip(powers.item_count-1, "%s · %s · %d pts · %s" % [label,power.family,power.cost,power.stat])
	var stock: Dictionary = state.economy.stock
	funds.text = "Oro %d · Metal %d · Esencia %d · Fragmentos %d" % [state.shop.wallet.gold,stock.metal,stock.essence,stock.shards]
	for type in _buttons:
		_buttons[type].disabled = not authority.cube_unlocked() and type != "clear"
		_buttons[type].tooltip_text = "Requiere nivel 70 y Maestro." if _buttons[type].disabled else ACTION_NAMES[type]
	var assignments: Array = []
	for f in FAMILIES: assignments.append("%s: %s" % [f,str(state.cube.assigned[f]) if state.cube.assigned[f] != null else "vacío"])
	_assignments.text = "Asignaciones\n" + "\n".join(assignments)
	_selection_changed()
	if powers.get_selected_items().size() == 1: _show_power(false)
	else: _power_detail.text = "Seleccioná un poder."
	_update_assign_button()
	update_budget()

func update_budget() -> void:
	var result: Dictionary = stat_provider.call() if stat_provider.is_valid() else {}
	var resonance: Dictionary = result.get("resonance",{})
	budget_label.text = "Recetas: nivel 70 y Maestro." if not authority.cube_unlocked() else "Cubo habilitado. Retirá gemas y desequipá antes de consumir una pieza."
	_sets.text = "Sin conjuntos equipados."
	_effects.text = "Sin efectos de resonancia."
	if resonance.is_empty(): return
	budget_label.text += "\nPresupuesto conjunto: %d/%d · Cubo %d" % [resonance.spent,resonance.budget,resonance.cubeSpent]
	_effects.text = "Poderes y condiciones"
	if not resonance.gear.sets.is_empty(): _sets.text = "Conjuntos equipados"
	for group in resonance.gear.sets:
		_sets.text += "\n%s: %d piezas" % [group.name,group.equipped]
		for bonus in group.bonuses:
			_sets.text += " · %d=%s" % [bonus.pieces,STATUS.get(bonus.status,bonus.status)]
	for power in resonance.gear.powers.effects + resonance.effects:
		_effects.text += "\n%s: %s" % [power.name,STATUS.get(power.status,power.status)]

func _power_selected(_i: int) -> void:
	_clear_pending()
	_show_power(true)
	_update_assign_button()

func _update_assign_button() -> void:
	var reason := ""
	if not authority.cube_unlocked(): reason = "Requiere nivel 70 y Maestro."
	else:
		reason = "Seleccioná un poder desbloqueado."
		for power in authority.cube_catalog():
			if power.id != _selected(powers): continue
			reason = "Extraé este poder primero." if not power.unlocked else ("Elegí la familia del poder." if power.family != family.get_item_text(family.selected) else "")
			break
	_buttons.assign.disabled = not reason.is_empty()
	_buttons.assign.tooltip_text = reason if not reason.is_empty() else "Asignar poder"

func _show_power(select_family: bool) -> void:
	var selected := _selected(powers)
	for power in authority.cube_catalog():
		if power.id != selected: continue
		if select_family: family.select(FAMILIES.find(power.family))
		_power_detail.text = "%s\n%s %.3f · %s\nCondición: %s" % [power.name,power.stat,power.value,power.family,str(power.condition)]
		_power_detail.text += "\nCoste de presupuesto: %d puntos\n%s" % [power.cost,"Desbloqueado" if power.unlocked else "Bloqueado: extraé el poder antes de asignarlo."]
		return

func _selection_changed() -> void:
	_clear_pending()
	description.text = "Seleccioná una pieza para ver sus detalles."
	var info: Dictionary = authority.inspect(_selected(pieces))
	if not info.is_empty():
		var identity: Dictionary = info.get("identity",{})
		if identity.get("unique") != null:
			var u: Dictionary = identity.unique
			description.text = "%s · %s %.3f · %d pts · condición: %s" % [u.name,u.stat,u.value,u.cost,str(u.condition)]
		elif identity.get("set") != null: description.text = "Conjunto: " + identity.set.name
		else: description.text = "Pieza sin poder único ni conjunto."
		description.text = pieces.get_item_tooltip(pieces.get_selected_items()[0]) + "\n\n" + description.text

func _amounts(amounts: Dictionary) -> String:
	var parts: Array = []
	for key in amounts: parts.append("%s %d" % [key,amounts[key]])
	return ", ".join(parts) if not parts.is_empty() else "sin cargo"

func _confirm_pending()->void:
	if _pending.is_empty() or not panel.visible: return
	_action(str(_pending.type))

func _action(type: String) -> void:
	if not _buttons.has(type): return
	var fields := {"itemId":_selected(pieces),"powerId":_selected(powers),
		"family":family.get_item_text(family.selected),"slot":slot.get_item_text(slot.selected)}
	var quote: Dictionary = authority.quote(type,fields)
	if quote.is_empty() or not quote.get("affordable",false):
		_clear_pending()
		Style.set_feedback(status, "Receta no disponible: revisá nivel, dificultad, pieza, familia y fondos.", false, true)
		return
	var request := {"type":type,"fields":fields,"quote":quote}
	if _pending != request:
		_clear_pending()
		_pending = request
		_buttons[type].text = "Confirmar " + ACTION_NAMES[type]
		Style.set_feedback(status,"%s · Coste: %s · Ganancia: %s. Revisá antes de confirmar."%[ACTION_NAMES[type],_amounts(quote.cost),_amounts(quote.gain)])
		_confirm.disabled=false
		_confirm.text="Confirmar "+ACTION_NAMES[type]
		return
	_clear_pending()
	var result: Dictionary = authority.execute(type,fields)
	Style.set_feedback(status, "Operación rechazada: estado intacto." if result.is_empty() else "Confirmado · Costo: %s · Ganancia: %s" % [_amounts(result.cost),_amounts(result.gain)], not result.is_empty(), result.is_empty())
