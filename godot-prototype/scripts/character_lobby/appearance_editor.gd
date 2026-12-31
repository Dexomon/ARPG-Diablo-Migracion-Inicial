extends VBoxContainer
## Local drafts live only for the duration of this creation session.
signal changed
signal gesture_requested(clip: String)
const GESTURES := {
	"idle":"Reposo", "walk":"Caminar", "run":"Correr", "cleave":"Barrido",
	"smash":"Martillazo", "slash":"Corte", "palm":"Palma", "draw":"Arco",
	"cast":"Conjuro", "reap":"Siega", "invoke":"Invocación", "ward":"Protección",
	"channel":"Canalizar", "lunge":"Embestida", "slip":"Esquiva", "flinch":"Impacto",
	"defeat":"Caída"
}
var _demo := HBoxContainer.new()
var _gesture := OptionButton.new()
var _can_preview := false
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
const Affinities = preload("res://scripts/integration_c/encargo_affinities.gd")
var _attire := OptionButton.new()
var _style_note: Label
var _sex := OptionButton.new()
var _actual_slots: Array = []
var _lineage := OptionButton.new()
var _info: Label
var _pros: Label
var _cons: Label
var _labels := {}
var _saved := {}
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
	var chooser := HBoxContainer.new()
	add_child(chooser)
	Style.label(chooser,"Linaje",15,Style.GOLD).custom_minimum_size.x = 55
	_lineage.name = "Lineage"
	_lineage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_lineage.custom_minimum_size.y = 38
	for key in Look.Lineages.LOOKS:
		_lineage.add_item(Look.Lineages.LOOKS[key].name)
		_lineage.set_item_metadata(_lineage.item_count-1,key)
	_lineage.item_selected.connect(_choose_lineage)
	chooser.add_child(_lineage)
	var sex_row := HBoxContainer.new()
	add_child(sex_row)
	Style.label(sex_row,"Sexo",15,Style.GOLD).custom_minimum_size.x = 55
	_sex.name = "Sex"
	_sex.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sex.custom_minimum_size.y = 38
	for label in Look.SEX_LABELS.values(): _sex.add_item(label)
	_sex.item_selected.connect(_choose_sex)
	sex_row.add_child(_sex)
	var style_row := HBoxContainer.new()
	add_child(style_row)
	Style.label(style_row,"Estilo",15,Style.GOLD).custom_minimum_size.x = 55
	_attire.name = "Attire"
	_attire.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_attire.custom_minimum_size.y = 38
	for caption in Look.ATTIRE_LABELS.values(): _attire.add_item(caption)
	_attire.item_selected.connect(_choose_attire)
	style_row.add_child(_attire)
	_style_note = Style.label(self,"La coraza se ve en las hombreras y conserva sus estadísticas.",13,Style.MUTED,true)
	_style_note.hide()
	var detail := VBoxContainer.new()
	var more := Style.button(chooser,"Afinidades",func(): detail.visible = not detail.visible)
	more.custom_minimum_size.x = 111
	more.toggle_mode = true
	add_child(detail)
	detail.hide()
	_info = Style.label(detail,"",14,Style.INK,true)
	Style.label(detail,"Propuesta para revisión · sin efecto en combate",14,Style.GOLD,true)
	_pros = Style.label(detail,"",14,Color("a7e6c4"),true)
	_cons = Style.label(detail,"",14,Color("efb6a0"),true)
	add_child(_demo)
	_demo.hide()
	_gesture.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for clip in GESTURES:
		_gesture.add_item(GESTURES[clip])
	_demo.add_child(_gesture)
	Style.button(_demo,"Ver gesto",_play_gesture).custom_minimum_size.x = 111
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
		_labels[key] = Style.label(cell,PARTS[key][0],13,Style.GOLD)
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

func allow_preview(enabled: bool) -> void:
	_can_preview = enabled
	_demo.visible = enabled and not _cls.is_empty() and _supports_gestures(_drafts[_cls])

func _supports_gestures(draft: Dictionary) -> bool:
	return Look.lineage(draft)!="human" or Look.sex(draft)=="f" or Look.attire(draft)!="classic"

func _play_gesture() -> void:
	if _demo.is_visible_in_tree() and _gesture.selected>=0:
		gesture_requested.emit(GESTURES.keys()[_gesture.selected])

func _choose_attire(index: int) -> void:
	if _cls.is_empty() or index<0 or index>=Look.ATTIRE_LABELS.size(): return
	var choice: String = Look.ATTIRE_LABELS.keys()[index]
	if not Look.allows_attire(Look.sex(_drafts[_cls]),choice): return
	if choice==Look.attire(_drafts[_cls]): return
	_drafts[_cls] = Look.with_attire(_drafts[_cls],choice)
	_refresh()
	changed.emit()

func _choose_sex(index: int) -> void:
	if _cls.is_empty() or index<0 or index>=Look.SEX_LABELS.size(): return
	var choice: String = Look.SEX_LABELS.keys()[index]
	if Look.sex(_drafts[_cls])==choice: return
	_drafts[_cls] = Look.with_sex(_drafts[_cls],choice)
	_refresh()
	changed.emit()

func load_saved(row: Dictionary) -> void:
	clear_drafts()
	var draft := Look.normalized(row.classId,row.get("appearance",{}))
	_drafts[row.classId] = Look.defaults(row.classId) if draft.is_empty() else draft
	_actual_slots = row.get("worn",[]).duplicate()
	_lineage.disabled = true
	_gear.text = "Ver mi equipo"
	_gear.tooltip_text = "Mostrar las piezas que lleva este personaje"
	_gear.set_pressed_no_signal(true)
	select_class(row.classId)

func clear_drafts() -> void:
	_cls = ""
	_drafts.clear()
	_saved.clear()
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
	if not _gear.button_pressed: return []
	return _actual_slots.duplicate() if _lineage.disabled else Look.PREVIEW.duplicate()

func _choose_lineage(index: int) -> void:
	if _lineage.disabled or _cls.is_empty() or index<0 or index>=_lineage.item_count: return
	var key: String = _lineage.get_item_metadata(index)
	var prior: Dictionary = _drafts[_cls]
	if key==Look.lineage(prior): return
	_saved[_cls+"/"+Look.lineage(prior)] = prior
	var next: Dictionary = _saved.get(_cls+"/"+key,{})
	if next.is_empty():
		next = Look.for_lineage(_cls,key)
		for part in ["top","lower","shoe","helmet"]:
			next[part] = prior[part]
		for channel in Look.CHANNELS:
			if channel not in ["skin","hair"]:
				next.colors[channel] = prior.colors[channel]
	if prior.has("sex") or next.has("sex"):
		next = Look.with_sex(next,Look.sex(prior))
	_drafts[_cls] = Look.with_attire(next,Look.attire(prior))
	_refresh()
	changed.emit()

func _reset() -> void:
	var prior: Dictionary = _drafts[_cls]
	var fresh := Look.for_lineage(_cls,Look.lineage(prior))
	_drafts[_cls] = Look.with_sex(fresh,prior.sex) if prior.has("sex") else fresh
	_refresh()
	changed.emit()

func _refresh() -> void:
	var draft: Dictionary = _drafts[_cls]
	var race := Look.lineage(draft)
	var classic := Look.attire(draft)=="classic"
	var styles := Look.ATTIRE_LABELS.keys()
	for i in styles.size():
		_attire.set_item_disabled(i,not Look.allows_attire(Look.sex(draft),styles[i]))
	_attire.select(styles.find(Look.attire(draft)))
	_attire.tooltip_text = "Víspera está disponible en la variante femenina." if Look.sex(draft)=="m" else ""
	_style_note.visible = not classic
	_fields.top.disabled = not classic
	_labels.top.text = "Prenda superior" if classic else "Prenda clásica"
	_fields.top.tooltip_text = "" if classic else "Elegí el estilo Clásico para cambiar esta prenda."
	_sex.select(Look.SEX_LABELS.keys().find(Look.sex(draft)))
	_lineage.select(Look.Lineages.LOOKS.keys().find(race))
	_info.text = Look.Lineages.NOTES[race]
	_pros.text = "Ventajas propuestas\n"+Affinities.describe(race,true)
	_cons.text = "Desventajas propuestas\n"+Affinities.describe(race,false)
	var human := race=="human"
	if human: _pros.text = "Neutral · sin ventajas ni penalizaciones."
	_cons.visible = not human
	_demo.visible = _can_preview and _supports_gestures(draft)
	_gesture.select(0)
	var face_label := "Sin astas" if race=="vaelun" else ("Sin barba" if race=="durgan" else "Anguloso")
	var female := Look.sex(draft)=="f"
	if female and race=="durgan": face_label = "Anguloso"
	for id in ["face","haircut"]:
		var options: Array = PARTS[id] if human else (["Fisonomía","Original",face_label] if id=="face" else ["Adorno","Natural","Diadema","Pendientes"])
		if female and human:
			if id=="face": options = ["Rostro","Franco","Pintura","Aros","Monóculo","Aros y pintura","Fino"]
			else: options = ["Cabello","Rapado","Corto","Rodete","Dos trenzas","Sombrero","Capucha","Turbante"]
		_labels[id].text = options[0]
		var select: OptionButton = _fields[id]
		select.clear()
		for i in range(1,options.size()):
			select.add_item(options[i],i-1)
	_fields.shoe.disabled = race=="vaelun"
	_labels.shoe.text = "Pezuñas" if race=="vaelun" else "Calzado"
	_fields.shoe.tooltip_text = "Las botas equipadas cubren las pezuñas." if race=="vaelun" else ""
	_chips.hair.text = "Pelo" if human else "Detalles"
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
	if _channel not in ["skin","hair"]: return PALETTE
	var key := Look.lineage(_drafts[_cls])
	if key=="human": return COMPLEXIONS
	var style: Dictionary = Look.Lineages.LOOKS[key]
	var samples := {"Piel natural":style.skin[0],"Piel alternativa":style.skin[1],
		"Detalle natural":style.hair[0],"Detalle alternativo":style.hair[1]}
	for label in ["Nieve","Trigo","Ámbar","Caoba","Nogal","Tinta","Canela","Arena"]:
		samples[label] = COMPLEXIONS[label]
	return samples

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
	var kind := Look.lineage(_drafts[_cls]) if _channel in ["skin","hair"] else "cloth"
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
	_tint_name.text = "%s  ·  #%s  ·  Mezclar" % [_chips[_channel].text,hex.to_upper()]
	if _picker.color.to_html(false)!=hex: _picker.color = Color(hex)
