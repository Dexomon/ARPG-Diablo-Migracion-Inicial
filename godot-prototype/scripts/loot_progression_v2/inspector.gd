extends "res://scripts/build_inspector_view/inspector.gd"
## The existing validator checks both lists, identity and metrics. This
## presentation never sends a quote, equip intent or purchase request.
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
const Rewards = preload("res://scripts/integration/world_v2_rewards.gd")
const PERCENT := ["additive","critChance","critExtra","reduction","block","cooldown",
	"resourceCost","healthPct","skillDamage","resourceGeneration","dodge"]
const TITLES := {
	"weapon":"Daño de arma", "flat":"Daño plano", "health":"Vida", "armor":"Armadura",
	"resistance":"Resistencia", "str":"Fuerza", "dex":"Destreza", "int":"Inteligencia",
	"vit":"Vitalidad", "additive":"Daño aditivo", "healthPct":"Vida adicional",
	"critChance":"Probabilidad crítica", "critExtra":"Daño crítico", "skillDamage":"Daño de habilidad",
	"resourceCost":"Reducción de coste", "resourceGeneration":"Generación de recurso",
	"attacksPerSecond":"Ataques/s", "reduction":"Reducción general", "block":"Bloqueo",
	"cooldown":"Reducción de enfriamiento", "dodge":"Esquiva", "dodgeRating":"Índice de esquiva"
}
var rewards: Rewards
var _slot := OptionButton.new()
var _candidate := OptionButton.new()
var _all := CheckButton.new()
var _revision := 0
var _last := {}
var preferred := ""

func setup() -> void:
	layer = 7
	panel.theme = Style.theme()
	panel.focus_mode = Control.FOCUS_ALL
	heading.text = "Comparar equipo · sin efectos temporales"
	_slot.add_item("Todas las ranuras")
	for slot in Filter.SLOTS:
		_slot.add_item(str(slot).capitalize())
	controls.add_child(_slot)
	_candidate.fit_to_longest_item = false
	_candidate.clip_text = true
	_candidate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls.add_child(_candidate)
	_all.text = "Incluir fuentes sin cambios"
	body.add_child(_all)
	body.move_child(_all, controls.get_index() + 1)
	_slot.item_selected.connect(func(_index): _populate())
	_candidate.item_selected.connect(func(_index): refresh())
	_all.toggled.connect(func(_value): rebuild())
	confirm.hide()
	cancel.hide()
	provider = _model
	Style.focus_when_open(panel, _candidate)

func toggle() -> void:
	if panel.visible:
		panel.hide()
		return
	_slot.select(0)
	_populate()
	panel.show()

func _populate() -> void:
	_candidate.clear()
	var index := 0
	for item in rewards.inventory.bag():
		if _slot.selected > 0 and Filter.SLOTS[_slot.selected - 1] != item.slot:
			continue
		var i := _candidate.item_count
		_candidate.add_item("%d · %s" % [i + 1, rewards.inventory.label_for(item)])
		_candidate.set_item_metadata(i, item.id)
		if item.id == preferred:
			index = i
	preferred = ""
	_candidate.disabled = _candidate.item_count == 0
	if _candidate.disabled:
		_candidate.add_item("Sin piezas en la mochila para esta selección")
	_candidate.select(index)
	refresh()

func _model() -> Dictionary:
	if _candidate.disabled or _candidate.selected < 0:
		return {}
	var snapshot := rewards.replacement_view(_candidate.get_item_metadata(_candidate.selected))
	if snapshot.is_empty():
		return {}
	if snapshot != _last:
		_last = snapshot.duplicate(true)
		_revision += 1
	snapshot.revision = _revision
	return snapshot

func rebuild() -> void:
	super.rebuild()
	scroll.scroll_vertical = 0
	if _candidate.disabled:
		detail.text = "Recogé una pieza o elegí otra ranura."

func draw_rows() -> void:
	_line("En uso · " + data.current, Style.ACCENT)
	var blocked := reason()
	if not blocked.is_empty():
		_line("Sin comparación · " + blocked, Style.ERROR)
		return
	for metric in data.comparison.metrics:
		var delta: float = metric.new - metric.old
		var color := Style.MUTED if delta == 0 else (Style.GOOD if delta > 0 else Style.ERROR)
		_line("%s    %.2f → %.2f    (%+.2f)" % [metric.name, metric.old, metric.new, delta], color)
	if data.priorBudget != null and data.nextBudget != null:
		_line("Puntos de resonancia usados    %d → %d" % [data.priorBudget, data.nextBudget], Style.ACCENT)
	if not data.priorSets.is_empty() or not data.nextSets.is_empty():
		_sets("Ahora", data.priorSets)
		_sets("Con la pieza", data.nextSets)
	_line("Fuentes de equipo antes de los límites", Style.ACCENT)
	var before := {}
	var after := {}
	for row in data.before:
		before[row.id] = row
	for row in data.after:
		after[row.id] = row
	for id in before:
		if not after.has(id):
			_source("Se pierde", before[id], Style.ERROR)
		elif before[id] != after[id]:
			_source("Anterior", before[id], Style.MUTED)
			_source("Nuevo", after[id], Style.ACCENT)
		elif _all.button_pressed:
			_source("Se conserva", before[id], Style.MUTED)
	for id in after:
		if not before.has(id):
			_source("Se incorpora", after[id], Style.GOOD)
	detail.text = "Comparación informativa. Para cambiar de equipo, usá la mochila."

func _sets(caption: String, groups: Array) -> void:
	var states := {"active":"activo", "class":"otra clase", "pieces":"faltan piezas",
		"budget":"sin presupuesto", "condition":"condición inactiva"}
	if groups.is_empty():
		_line(caption + " · Sin conjuntos", Style.MUTED)
	for group in groups:
		var bonuses := PackedStringArray()
		for bonus in group.bonuses:
			bonuses.append("%d: %s" % [bonus.pieces, states.get(bonus.status, bonus.status)])
		_line("%s · %s × %d · %s" % [caption, group.name, group.equipped, " · ".join(bonuses)])

func _source(tag: String, row: Dictionary, color: Color) -> void:
	var value := "%.3f" % row.value
	if row.stat in PERCENT:
		value = "%.3f%%" % (100.0 * row.value)
	var text := "%s · %s · %s %s" % [tag, row.category, TITLES.get(row.stat, row.stat), value]
	_line(text, color)
	var label := rows.get_child(-1) as Label
	label.mouse_filter = Control.MOUSE_FILTER_PASS
	label.tooltip_text = "%s · %s" % [row.source, row.id]
