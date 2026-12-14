extends PanelContainer

signal action_requested(request: Dictionary)
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Symbols = preload("res://scripts/ui/item_symbols.gd")
var art := Symbols.new()
var revision := -1
var gem_list := ItemList.new()
var scroll := ScrollContainer.new()
var choices := VBoxContainer.new()
var confirm := Button.new()
var message := Label.new()
var heading := Label.new()
var provider: Callable
var pending := {}
var sent := false

func _ready() -> void:
	theme = Style.theme()
	var frame := VBoxContainer.new()
	add_child(frame)
	heading.text = "Taller de engarces"
	heading.add_theme_color_override("font_color",Style.ACCENT)
	heading.add_theme_font_size_override("font_size",26)
	frame.add_child(heading)
	var body := HBoxContainer.new()
	body.size_flags_vertical = SIZE_EXPAND_FILL
	frame.add_child(body)
	body.add_child(gem_list)
	gem_list.custom_minimum_size.x = 185
	gem_list.fixed_icon_size = Vector2i(32,32)
	gem_list.item_selected.connect(_select_gem)
	body.add_child(scroll)
	scroll.clip_contents = true
	scroll.follow_focus = true
	scroll.size_flags_horizontal = SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.add_child(choices)
	choices.size_flags_horizontal = SIZE_EXPAND_FILL
	frame.add_child(message)
	message.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	frame.add_child(confirm)
	Style.Jade.action(confirm)
	confirm.text = "Confirmar engarce"
	confirm.disabled = true
	confirm.pressed.connect(_confirm)

func configure(model: Dictionary) -> bool:
	return refresh(model)

func refresh(model: Dictionary) -> bool:
	if not is_node_ready() or not model.get("revision") is int or model.revision <= revision: return false
	if not model.get("gems") is Array or not model.get("targets") is Callable or not model.targets.is_valid(): return false
	var ids := {}
	for gem in model.gems:
		if not gem is Dictionary or not gem.get("id") is String or gem.id.is_empty() or ids.has(gem.id) or not gem.get("type") is String or not gem.has("rank"): return false
		ids[gem.id] = true
	revision = model.revision
	provider = model.targets
	sent = false
	_clear()
	gem_list.clear()
	for gem in model.gems:
		var i := gem_list.add_item("%s · R%d" % [gem.type.capitalize(),gem.rank],art.gem_icon(gem))
		gem_list.set_item_metadata(i,gem.id)
	message.text = str(model.get("error","Elegí una gema." if gem_list.item_count else "Sin gemas sueltas."))
	return true

func _clear() -> void:
	for child in choices.get_children():
		choices.remove_child(child)
		child.queue_free()
	pending.clear()
	confirm.disabled = true
	scroll.scroll_vertical = 0

func _select_gem(index: int) -> void:
	_clear()
	if sent or not provider.is_valid(): return
	var id: String = gem_list.get_item_metadata(index)
	var targets: Array = provider.call(id)
	message.text = "Elegí un hueco para revisar el coste." if targets.size() else "Sin huecos compatibles."
	for target in targets:
		var button := Button.new()
		button.text = "%s · %s · Hueco %d" % ["EQUIPADO" if target.get("equipped",false) else "Mochila",target.label,target.index+1]
		if target.get("equipped",false):button.add_theme_color_override("font_color",Color("#83cca2"))
		button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		button.custom_minimum_size.y = 46
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		choices.add_child(button)
		button.pressed.connect(_choose.bind(id,target.duplicate(true),revision))

func _choose(gem: String, target: Dictionary, rev: int) -> void:
	if sent or revision != rev: return
	pending = {"gemId":gem,"itemId":target.itemId,"index":target.index,"cost":target.cost.duplicate(true)}
	var amounts := PackedStringArray()
	for key in target.cost:
		if target.cost[key] != 0: amounts.append("%s %s" % [target.cost[key],key])
	message.text = "%s · Hueco %d · %s" % [target.label,target.index+1,", ".join(amounts) if amounts.size() else "Sin coste"]
	confirm.disabled = false

func _confirm() -> void:
	if pending.is_empty() or sent: return
	sent = true
	confirm.disabled = true
	var request := pending.duplicate(true)
	request.merge({"type":"insert","revision":revision})
	message.text = "Esperando respuesta del taller…"
	action_requested.emit(request)
