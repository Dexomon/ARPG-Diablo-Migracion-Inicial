extends VBoxContainer
## Local drafts live only for the duration of this creation session.
signal changed
const Look = preload("res://scripts/character/appearance.gd")
const Style = preload("res://scripts/character_lobby/lobby_theme.gd")
const PARTS := {
	"face":["Rostro","Franco","Barba corta","Aros","Monóculo","Barba larga","Fino"],
	"haircut":["Cabello","Rapado","Corto","Rodete","Trenza","Sombrero","Capucha","Turbante"],
	"build":["Complexión","Media","Robusta","Esbelta"],
	"top":["Prenda superior","Jubón","Cuello alto","Capa","Estola"],
	"lower":["Prenda inferior","Faldón","Túnica","Manto","Tabardo"],
	"shoe":["Calzado","Zapato","Correas","Hebilla"]
}
const LABELS := {"skin":"Piel","hair":"Pelo","cloth":"Ropa","trim":"Bordes","pants":"Pantalón",
	"armor":"Armadura","gloves":"Guantes","boots":"Botas","shoes":"Zapatos"}
const PALETTE := {
	"Marfil":"eedfbc","Ocre":"d8a549","Cobre":"ac6137","Granate":"913746","Ciruela":"593453","Índigo":"453c79",
	"Zafiro":"335687","Petróleo":"245764","Jade":"307058","Musgo":"64734a","Acero":"80899a","Carbón":"262431"
}
const COMPLEXIONS := {
	"Porcelana":"f5d4b7","Arena":"e9b890","Canela":"d49a6b","Miel":"bb855d","Castaña":"965f41","Ébano":"58352c",
	"Nieve":"e8e0cd","Trigo":"c8a369","Ámbar":"af6432","Caoba":"7c392b","Nogal":"543328","Tinta":"292028"
}
var _cls := ""
var _drafts := {}
var _channel := "cloth"
var _palette_kind := ""
var _fields := {}
var _chips := {}
var _samples: Array[Button] = []
var _body := GridContainer.new()
var _palette := VBoxContainer.new()
var _picker := ColorPickerButton.new()
var _tint_name: Label
var _gear := CheckBox.new()
var _helmet := CheckBox.new()
var _shapes_tab: Button
var _colors_tab: Button

func _ready() -> void:
	theme = Style.theme()
	var tabs := HBoxContainer.new()
	add_child(tabs)
	_shapes_tab = Style.button(tabs,"Rasgos y ropa",_tab.bind(false))
	_colors_tab = Style.button(tabs,"Tintes",_tab.bind(true))
	for b in [_shapes_tab,_colors_tab]:
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.toggle_mode = true
	var reset := Style.button(tabs,"Restaurar",_reset)
	reset.custom_minimum_size.x = 92
	reset.tooltip_text = "Recuperar los rasgos y colores de esta clase"
	_body.columns = 2
	add_child(_body)
	for key in PARTS:
		var cell := VBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_body.add_child(cell)
		Style.label(cell,PARTS[key][0],13,Style.GOLD)
		var field := OptionButton.new()
		field.custom_minimum_size.y = 36
		for i in Look.SHAPES[key].size():
			field.add_item(PARTS[key][i+1],Look.SHAPES[key][i])
		field.item_selected.connect(_shape.bind(key))
		cell.add_child(field)
		_fields[key] = field
	add_child(_palette)
	var channels := GridContainer.new()
	channels.columns = 3
	_palette.add_child(channels)
	for key in Look.CHANNELS:
		var chip := Style.button(channels,LABELS[key],_select_channel.bind(key))
		chip.toggle_mode = true
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chip.custom_minimum_size.x = 98
		chip.add_theme_font_size_override("font_size",14)
		_chips[key] = chip
	var shades := GridContainer.new()
	shades.columns = 6
	_palette.add_child(shades)
	for i in PALETTE.size():
		var swatch := Style.button(shades,"",_sample.bind(i))
		swatch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		swatch.custom_minimum_size.x = 39
		_samples.append(swatch)
	var mix := HBoxContainer.new()
	_palette.add_child(mix)
	_tint_name = Style.label(mix,"",14,Style.INK)
	_tint_name.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_picker.custom_minimum_size = Vector2(86,38)
	_picker.edit_alpha = false
	_picker.tooltip_text = "Elegí un color personalizado"
	_picker.color_changed.connect(_color)
	mix.add_child(_picker)
	var toggles := HBoxContainer.new()
	add_child(toggles)
	_gear.text = "Probar equipo"
	_gear.tooltip_text = "Simula las piezas de tu clase. No entrega objetos."
	_gear.toggled.connect(func(_pressed: bool): changed.emit())
	toggles.add_child(_gear)
	_helmet.text = "Mostrar casco"
	_helmet.toggled.connect(_set_helmet)
	toggles.add_child(_helmet)
	Style.label(self,"La prueba es visual. En partida se ven las piezas equipadas.",13,Style.MUTED,true)
	_tab(false)

func _tab(colors: bool) -> void:
	_shapes_tab.set_pressed_no_signal(not colors)
	_colors_tab.set_pressed_no_signal(colors)
	_body.visible = not colors
	_palette.visible = colors
	if not colors and _gear.button_pressed: _gear.button_pressed = false

func clear_drafts() -> void:
	_cls = ""
	_drafts.clear()
	_channel = "cloth"
	_gear.set_pressed_no_signal(false)
	_tab(false)

func select_class(cls: String) -> void:
	visible = Look.STYLES.has(cls)
	if not visible or _cls==cls: return
	_cls = cls
	if not _drafts.has(cls): _drafts[cls] = Look.defaults(cls)
	_refresh()

func value() -> Dictionary:
	return _drafts.get(_cls,{}).duplicate(true)

func worn() -> Array:
	return Look.PREVIEW.duplicate() if _gear.button_pressed else []

func _reset() -> void:
	_drafts[_cls] = Look.defaults(_cls)
	_refresh()
	changed.emit()

func _refresh() -> void:
	var draft: Dictionary = _drafts[_cls]
	for key in _fields:
		var field: OptionButton = _fields[key]
		field.select(field.get_item_index(draft[key]))
	_helmet.set_pressed_no_signal(draft.helmet)
	_refresh_colors()

func _shape(index: int, key: String) -> void:
	_drafts[_cls][key] = _fields[key].get_item_id(index)
	if key in ["top","haircut","shoe"]: _gear.set_pressed_no_signal(false)
	changed.emit()

func _set_helmet(enabled: bool) -> void:
	_drafts[_cls].helmet = enabled
	_gear.set_pressed_no_signal(true)
	changed.emit()

func _select_channel(key: String) -> void:
	_channel = key
	if key in ["armor","boots","gloves"]: _gear.button_pressed = true
	elif key in ["cloth","hair","shoes"]: _gear.button_pressed = false
	_refresh_colors()

func _swatches() -> Dictionary:
	return COMPLEXIONS if _channel in ["skin","hair"] else PALETTE

func _sample(index: int) -> void:
	_color(Color(_swatches().values()[index]))

func _color(tint: Color) -> void:
	var html := tint.to_html(false)
	if _drafts[_cls].colors[_channel]==html: return
	_drafts[_cls].colors[_channel] = html
	_refresh_colors()
	changed.emit()

func _refresh_colors() -> void:
	var colors: Dictionary = _drafts[_cls].colors
	for key in _chips:
		var chip: Button = _chips[key]
		chip.set_pressed_no_signal(key==_channel)
		if chip.get_meta(&"tint","")==colors[key]: continue
		chip.set_meta(&"tint",colors[key])
		var chip_box := Style.box(Style.PANEL,Color(colors[key]),1,6)
		chip_box.border_width_left = 7
		chip.add_theme_stylebox_override("normal",chip_box)
	var hex: String = colors[_channel]
	var palette := _swatches()
	var kind := "natural" if _channel in ["skin","hair"] else "cloth"
	for i in _samples.size():
		var swatch := _samples[i]
		var tone: String = palette.values()[i]
		swatch.tooltip_text = palette.keys()[i]
		swatch.text = "✓" if tone==hex else ""
		if _palette_kind==kind: continue
		var fill := Color(tone)
		for state in ["normal","hover","pressed"]:
			swatch.add_theme_stylebox_override(state,Style.box(fill,Style.LINE if state=="normal" else Style.GOLD,2,3))
		for state in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
			swatch.add_theme_color_override(state,Color.BLACK if fill.get_luminance()>.53 else Color.WHITE)
	_palette_kind = kind
	_tint_name.text = "%s  ·  #%s  ·  Mezclar" % [LABELS[_channel],hex.to_upper()]
	if _picker.color.to_html(false)!=hex: _picker.color = Color(hex)
