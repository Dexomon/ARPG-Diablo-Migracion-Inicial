extends PanelContainer
signal recipe_requested(request: Dictionary)
signal service_requested(service: String)
const Catalog = preload("recipe_catalog.gd")
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
const Art = preload("res://scripts/ui/item_symbols.gd")
var art := Art.new()
var revision := -1
var rows := {}
var selected := ""
var sent := false
var search := LineEdit.new()
var artisan := OptionButton.new()
var list := ItemList.new()
var detail := Label.new()
var confirm := Button.new()
var cancel := Button.new()
var jewel := Button.new()
var combine := Button.new()

func _ready():
	theme = Style.theme()
	var layout := VBoxContainer.new()
	add_child(layout)
	var header := HBoxContainer.new()
	layout.add_child(header)
	header.add_child(artisan)
	for title in ["Herrería","Joyería","Cocina"]: artisan.add_item(title)
	header.add_child(search)
	search.placeholder_text = "Buscar receta, ranura o material"
	search.size_flags_horizontal = SIZE_EXPAND_FILL
	var columns := HBoxContainer.new()
	layout.add_child(columns)
	columns.size_flags_vertical = SIZE_EXPAND_FILL
	columns.add_child(list)
	list.size_flags_horizontal = SIZE_EXPAND_FILL
	list.fixed_icon_size = Vector2i(32,32)
	var scroll := ScrollContainer.new()
	columns.add_child(scroll)
	scroll.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(detail)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.size_flags_horizontal = SIZE_EXPAND_FILL
	var footer := HBoxContainer.new()
	layout.add_child(footer)
	for button in [jewel,combine,cancel,confirm]: footer.add_child(button)
	jewel.text = "Engarzar gema"
	combine.text = "Combinar gemas"
	jewel.pressed.connect(func(): service_requested.emit("socket"))
	combine.pressed.connect(func(): service_requested.emit("combine"))
	confirm.text = "Confirmar fabricación"
	cancel.text = "Cancelar"
	confirm.pressed.connect(_confirm)
	cancel.pressed.connect(_reset)
	artisan.item_selected.connect(func(_i): _filter())
	search.text_changed.connect(func(_s): _filter())
	list.item_selected.connect(_inspect)
	_filter()

func refresh(model: Dictionary) -> bool:
	if not model.get("revision") is int or model.revision<=revision or not model.get("recipes") is Array: return false
	var next := {}
	for row in model.recipes:
		if not Catalog.valid(row) or next.has(row.id): return false
		next[row.id] = row.duplicate(true)
	rows = next
	revision = model.revision
	sent = false
	_filter()
	return true

func _reset():
	selected = ""
	list.deselect_all()
	detail.text = "Elegí una receta."
	confirm.disabled = true
	cancel.disabled = true

func _filter():
	_reset()
	list.clear()
	var role := artisan.get_item_text(artisan.selected)
	jewel.visible = role=="Joyería"
	combine.visible = jewel.visible
	confirm.visible = not jewel.visible
	cancel.visible = confirm.visible
	if jewel.visible: detail.text = "Elegí el servicio de joyería."
	for row in rows.values():
		if row.artisan != role: continue
		var terms := PackedStringArray([row.name,row.slot])
		for m in row.materials: terms.append(m.name)
		if not search.text.is_empty() and not search.text.to_lower() in " ".join(terms).to_lower(): continue
		var idx := list.add_item(row.name,art.icon(row.slot) if not row.slot.is_empty() else null)
		list.set_item_metadata(idx,row.id)

func _inspect(index: int):
	selected = list.get_item_metadata(index)
	var row: Dictionary = rows[selected]
	var knowledge := "Aprendida" if row.learned==true else ("Sin aprender" if row.learned==false else "Aprendizaje sin confirmar")
	var lines := PackedStringArray([row.name,knowledge,row.requirements,"Resultado "+("fijo" if row.outcome=="fixed" else "aleatorio"),row.description])
	for m in row.materials: lines.append("%s: %s / %d" % [m.name,str(m.owned) if m.owned!=null else "?",m.required])
	var allowed := Catalog.available(row)
	lines.append("Disponible" if allowed else "No disponible")
	detail.text = "\n".join(lines)
	confirm.disabled = sent or not allowed
	cancel.disabled = false

func _confirm():
	if sent or confirm.disabled or not rows.has(selected): return
	var row: Dictionary = rows[selected]
	if not Catalog.available(row): return
	sent = true
	confirm.disabled = true
	recipe_requested.emit({"revision":revision,"recipeId":selected,"action":row.action,
		"fields":row.fields.duplicate(true),"materials":row.materials.duplicate(true)})
