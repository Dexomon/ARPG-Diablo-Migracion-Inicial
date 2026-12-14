extends CanvasLayer
## The panel owns selection only. The receipt and both versions of a gem come
## from the same authority used to settle the expedition.
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Rewards = preload("res://scripts/integration/world_v2_rewards.gd")
const LEGENDS := {
	"coloso":["Corazón del Coloso", "Vida máxima", "", "permanente"],
	"depredador":["Eco del Depredador", "Daño aditivo", "afterDodge", "después de esquivar"],
	"abismo":["Lágrima del Abismo", "Daño de habilidad", "area", "en área"],
	"invocador":["Sello del Invocador", "Daño de habilidad", "summon", "con invocaciones"],
	"corona":["Corona de Cenizas", "Daño de habilidad", "alternating", "al alternar elementos"],
	"pulso":["Pulso Eterno", "Generación de recurso", "", "permanente"]
}
var rewards: Rewards
var panel: PanelContainer
var _rules
var _summary: Label
var _list: ItemList
var _awards: OptionButton
var _detail: Label
var _preview: Label
var _confirm: Button
var _feedback: Label
var _quote := {}

func _ready() -> void:
	layer = 6
	_rules = load(Rewards.Workshop.GEMS)
	panel = Style.panel(self)
	panel.hide()
	var body := Style.stack(panel, "Gemas legendarias", "Esc · cerrar",
		"Ganás una elección al cerrar una fisura extrema a tiempo. Recogé el botín y elegí a qué gema darle la XP.")
	_summary = Style.label(body, "", Style.ACCENT, 18)
	_list = Style.list(body, 1, 172)
	_list.item_selected.connect(_inspect)
	_detail = Style.label(body)
	var section := Style.section(body, "Premio de fisura", false)
	_awards = OptionButton.new()
	_awards.custom_minimum_size.y = 44
	section.add_child(_awards)
	_awards.item_selected.connect(func(_i): _inspect_selected())
	_preview = Style.label(section)
	_confirm = Style.button(section, "Aplicar XP", _apply)
	Style.Jade.action(_confirm)
	_feedback = Style.label(body)
	Style.focus_when_open(panel, _list)

func toggle() -> void:
	if panel.visible:
		panel.hide()
		return
	_feedback.text = ""
	_refresh()
	panel.show()

func _append(gem: Dictionary, location: String, stored: bool, types: Dictionary) -> void:
	if gem.kind != "legendary":
		return
	types[gem.type] = true
	var caption := "%s   ·   %s   ·   %s" % [LEGENDS[gem.type][0], _progress(gem.rank, gem.xp), location]
	var i := _list.add_item(caption)
	_list.set_item_metadata(i, {"gem":gem, "stored":stored})
	Style.decorate(_list, i, caption)
	if stored:
		_list.set_item_custom_fg_color(i, Style.MUTED)

func _refresh(preferred: String = "") -> void:
	var shop: Dictionary = rewards.workshop.snapshot().shop
	var types := {}
	var equipped := {}
	for piece in rewards.inventory.equipment().values():
		equipped[piece.id] = true
	_list.clear()
	for gem in shop.loose:
		_append(gem, "Suelta", false, types)
	for wrapper in shop.items:
		var id: String = wrapper.original.id
		var stored := rewards.inventory.is_stashed(id)
		var place := "Equipo" if equipped.has(id) else ("Alijo" if stored else "Mochila")
		for gem in wrapper.sockets:
			if gem != null:
				_append(gem, place + " · " + str(wrapper.original.slot).capitalize(), stored, types)
	var awards := rewards.pending_rift_gems()
	_summary.text = "Colección %d/%d    ·    Premios disponibles %d" % [types.size(), LEGENDS.size(), awards.size()]
	_awards.clear()
	for claim in awards:
		var n := _awards.item_count
		_awards.add_item("Fisura extrema %d   ·   Premio %d" % [awards[claim], n + 1])
		_awards.set_item_metadata(n, claim)
	_awards.disabled = awards.is_empty()
	if awards.is_empty():
		_awards.add_item("Sin premios disponibles")
	_awards.select(0)
	var choice := -1
	for i in _list.item_count:
		var row: Dictionary = _list.get_item_metadata(i)
		if row.gem.id == preferred:
			choice = i
			break
		if choice < 0 and not row.stored and row.gem.rank < 100:
			choice = i
	if _list.item_count > 0:
		_list.select(maxi(0, choice))
		_list.ensure_current_is_visible()
	_inspect_selected()

func _progress(rank: int, xp: int) -> String:
	if rank == 100:
		return "R100 · máximo"
	return "R%d · %d/%d XP" % [rank, xp, _rules.rank_cost(rank)]

func _effect(gem: Dictionary) -> String:
	var row: Array = LEGENDS[gem.type]
	var flags := {}
	if row[2] != "":
		flags[row[2]] = true
	# The family does not change legendary effects in 007E.
	var effect: Dictionary = _rules.gem_effect(gem, "anillo", flags)
	return "%s +%.2f%% (%s)" % [row[1], 100.0 * effect.value, row[3]]

func _inspect_selected() -> void:
	var selected := _list.get_selected_items()
	_inspect(-1 if selected.is_empty() else selected[0])

func _inspect(i: int) -> void:
	_quote = {}
	_confirm.disabled = true
	_confirm.text = "Aplicar XP"
	_feedback.text = ""
	_preview.text = ""
	if i < 0:
		_detail.text = "Aún no tenés gemas legendarias. Buscalas a nivel 70 en fisuras extremas, desde Maestro."
		return
	var row: Dictionary = _list.get_item_metadata(i)
	var gem: Dictionary = row.gem
	_detail.text = "Al equipar   ·   " + _effect(gem)
	if row.stored:
		_preview.text = "Retirá la pieza del alijo antes de mejorar su gema."
	elif gem.rank >= 100:
		_preview.text = "Esta gema alcanzó el rango máximo."
	elif rewards.inventory.level != 70:
		_preview.text = "Necesitás nivel 70."
	elif _awards.disabled:
		_preview.text = "Podés consultar tu colección sin gastar XP."
	else:
		_quote = rewards.quote_rift_gem(_awards.get_item_metadata(_awards.selected), gem.id)
		if _quote.is_empty():
			_preview.text = "Premio no disponible. Revisá el botín pendiente."
			return
		var future := gem.duplicate(true)
		future.rank = _quote.nextRank
		future.xp = _quote.nextXp
		_preview.text = "%s   →   %s\n%s" % [_progress(gem.rank, gem.xp), _progress(future.rank, future.xp), _effect(future)]
		_confirm.text = "Aplicar un premio a " + LEGENDS[gem.type][0]
		_confirm.disabled = false

func _apply() -> void:
	if not panel.visible or _quote.is_empty():
		return
	var offer := _quote
	_quote = {}
	_confirm.disabled = true
	var ok := rewards.commit_rift_gem(offer)
	_refresh(offer.gemId)
	var message := "La elección cambió. Revisá la nueva vista previa."
	if ok:
		message = "XP aplicada · %s · %s. Guardá el personaje V2 para conservar el cambio." % [LEGENDS[offer.type][0], _progress(offer.nextRank, offer.nextXp)]
	Style.set_feedback(_feedback, message, ok, not ok)
	_list.grab_focus()
