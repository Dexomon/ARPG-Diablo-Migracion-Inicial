extends VBoxContainer
## An embedded page. The caller retains ownership of pause, cancel and focus.
const Settings = preload("res://scripts/ui/menu_settings.gd")
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Signs = preload("res://scripts/ui/obsidian/insignia.gd")
var _volume := HSlider.new()
var _value := Label.new()
var _screen := OptionButton.new()
const GraphicsPanel = preload("res://scripts/ui/graphics_panel.gd")
var _graphics := GraphicsPanel.new()
var _general_tab: Button
var _graphics_tab: Button
var _notice: Label
var _cards: GridContainer
var _loading := false

func _group(key: String, title: String) -> VBoxContainer:
	var box := Style.section(_cards,title)
	var caption := box.get_child(0) as Label
	caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.remove_child(caption)
	var row := HBoxContainer.new()
	box.add_child(row)
	Signs.emblem(row,key,30)
	row.add_child(caption)
	box.add_child(HSeparator.new())
	return box

func _select(box: VBoxContainer, title: String, picker: OptionButton, choices: Array) -> void:
	Style.label(box,title,Style.MUTED,15)
	for text in choices:
		picker.add_item(str(text))
	picker.custom_minimum_size.y = 44
	picker.tooltip_text = title
	box.add_child(picker)
	picker.item_selected.connect(_edited)

func build(back: Callable) -> void:
	name = "AdventureOptions"
	var nav := HBoxContainer.new()
	add_child(nav)
	_general_tab = Style.button(nav,"General",_page.bind(false))
	_graphics_tab = Style.button(nav,"Gráficos",_page.bind(true))
	for tab in [_general_tab,_graphics_tab]:
		Style.Jade.tab(tab)
		tab.toggle_mode = true
		tab.custom_minimum_size.y = 44
		tab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cards = GridContainer.new()
	add_child(_cards)
	_cards.resized.connect(_fit)
	var audio := _group("audio","Sonido")
	var meter := HBoxContainer.new()
	audio.add_child(meter)
	Style.label(meter,"Volumen general",Style.MUTED,15).size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_value.add_theme_color_override("font_color",Style.ACCENT)
	meter.add_child(_value)
	_volume.min_value = 0
	_volume.max_value = 100
	_volume.step = 1
	_volume.custom_minimum_size.y = 44
	_volume.tooltip_text = "Volumen general · 0 para silenciar"
	audio.add_child(_volume)
	_volume.value_changed.connect(_meter)
	_volume.value_changed.connect(_edited)
	Style.label(audio,"Usá las flechas para ajustar de a un punto. El valor 0 silencia el juego.",Style.MUTED,15)
	var display := _group("display","Pantalla")
	_select(display,"Modo de pantalla",_screen,["Ventana","Pantalla completa"])
	Style.label(display,"En Gráficos podés ajustar la fluidez, los efectos y el color.",Style.MUTED,15)
	add_child(_graphics)
	_graphics.build(Settings.visual_defaults(),true,Style)
	_graphics.edited.connect(func(_values: Dictionary): _edited(0))
	_notice = Style.label(self,"",Style.MUTED,15)
	var actions := HFlowContainer.new()
	add_child(actions)
	Signs.mark(Style.button(actions,"Volver",back),"back")
	Style.button(actions,"Restablecer",_defaults)
	Style.Jade.action(Style.button(actions,"Aplicar cambios",_commit))
	_fit()
	reload()

func _page(graphics: bool) -> void:
	_cards.visible = not graphics
	_graphics.visible = graphics
	_general_tab.set_pressed_no_signal(not graphics)
	_graphics_tab.set_pressed_no_signal(graphics)

func _fit() -> void:
	_cards.columns = 2 if _cards.size.x >= 525 else 1

func _meter(v: float) -> void:
	_value.text = "%d %%" % int(v) if v > 0 else "Silencio"

func _edited(_value_changed: float) -> void:
	if not _loading:
		Style.set_feedback(_notice,"Cambios pendientes. Al volver se descartarán los ajustes sin aplicar.")

func reload() -> void:
	_page(false)
	_show_values(Settings.read(),Settings.read_visual())
	Style.set_feedback(_notice,"Preferencias de este dispositivo · Se aplican a todos tus personajes.")

func _defaults() -> void:
	_show_values(Settings.DEFAULTS,Settings.visual_defaults())
	_edited(0)

func _show_values(audio: Dictionary, display: Dictionary) -> void:
	_loading = true
	_volume.value = audio.volume
	_meter(audio.volume)
	_screen.select(int(audio.fullscreen))
	_graphics.load_values(display)
	_loading = false

func focus_first() -> void:
	_volume.grab_focus()

func _commit() -> void:
	var basic := {"volume":int(_volume.value),"fullscreen":_screen.selected == 1}
	var display := _graphics.values()
	if not Settings.write_visual(basic,display):
		Style.set_feedback(_notice,"No se pudo guardar la configuración. Los ajustes actuales se conservan.",false,true)
		return
	Settings.apply(basic)
	Settings.apply_visual(get_tree(),display)
	Style.set_feedback(_notice,"Preferencias guardadas. El límite efectivo depende de tu pantalla y del dispositivo.",true)

func admin_action(open: Callable, warning: String) -> void:
	var choices := VBoxContainer.new()
	add_child(choices)
	var details := VBoxContainer.new()
	var trigger := Style.button(choices,"Admin · Mapas y niveles",func():
		details.visible = not details.visible)
	choices.add_child(details)
	details.hide()
	Style.label(details,warning+". Se cerrará la sesión actual. Los cambios de Admin no se guardan.",Style.ACCENT,16)
	var confirm := Style.button(details,"Confirmar · Abrir Admin",func():
		if not open.is_valid() or not open.call():
			Style.set_feedback(_notice,"Sesión conservada. Volvé a un refugio y comprobá que puedas guardar antes de abrir Admin.",false,true))
	confirm.tooltip_text = warning
	trigger.visibility_changed.connect(func():
		if not trigger.is_visible_in_tree(): details.hide())
