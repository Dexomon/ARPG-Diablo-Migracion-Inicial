extends HFlowContainer
## Display only. The two lists keep their independent order, never their own inventory.
const Filters = preload("res://scripts/stash_core/filter_rules.gd")
signal filters_changed

var search := LineEdit.new()
var slot := OptionButton.new()
var rarity := OptionButton.new()
var order := OptionButton.new()
var favorites := CheckButton.new()

func _init() -> void:
	search.placeholder_text = "Buscar en ambos"
	search.tooltip_text = "Nombre, tipo, rareza o texto de la ficha"
	search.max_length = 80
	search.clear_button_enabled = true
	search.custom_minimum_size.x = 192
	search.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	search.text_changed.connect(_changed)
	add_child(search)
	slot.add_item("Ranura")
	for key in Filters.SLOTS: slot.add_item(key.capitalize())
	slot.tooltip_text = "Filtrar por ranura"
	rarity.add_item("Rareza")
	for key in Filters.RARITIES.slice(1): rarity.add_item(key.capitalize()+" +")
	rarity.tooltip_text = "Rareza mínima"
	for caption in ["Orden original", "Nombre", "Rareza", "Nivel de objeto"]:
		order.add_item(caption)
	order.tooltip_text = "Ordenar cada lista"
	for choice in [slot, rarity, order]:
		choice.item_selected.connect(_changed)
		add_child(choice)
	favorites.text = "Solo favoritos"
	favorites.toggled.connect(_changed)
	add_child(favorites)
	var clear := Button.new()
	clear.text = "Limpiar"
	clear.tooltip_text = "Restablecer búsqueda, filtros y orden"
	clear.pressed.connect(reset)
	add_child(clear)

func _changed(_value: Variant) -> void:
	filters_changed.emit()

func reset() -> void:
	search.text = ""
	slot.select(0)
	rarity.select(0)
	order.select(0)
	favorites.set_pressed_no_signal(false)
	filters_changed.emit()

static func normalized(value: String) -> String:
	return value.strip_edges().to_lower().replace("á","a").replace("é","e").replace("í","i").replace("ó","o").replace("ú","u")

func project(rows: Array) -> Array:
	var query := normalized(search.text)
	var config := Filters.default_filter()
	if slot.selected > 0: config.slots = [Filters.SLOTS[slot.selected - 1]]
	config.minRarity = Filters.RARITIES[rarity.selected]
	var visible_rows := []
	for row in rows:
		if favorites.button_pressed and not row.marked: continue
		if not query.is_empty() and not row.key.contains(query): continue
		if not Filters.matches(row.item, config): continue
		visible_rows.append(row)
	if order.selected > 0:
		visible_rows.sort_custom(_earlier)
	return visible_rows

func _earlier(a: Dictionary, b: Dictionary) -> bool:
	if order.selected == 2 and a.item.rarity != b.item.rarity:
		return Filters.RARITIES.find(a.item.rarity) > Filters.RARITIES.find(b.item.rarity)
	if order.selected == 3 and a.item.ilvl != b.item.ilvl:
		return a.item.ilvl > b.item.ilvl
	if a.title != b.title: return a.title < b.title
	return a.item.id < b.item.id
