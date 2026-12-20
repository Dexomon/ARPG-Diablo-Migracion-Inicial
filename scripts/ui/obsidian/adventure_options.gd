extends VBoxContainer
## An embedded page. The caller retains ownership of pause, cancel and focus.
const Settings = preload("res://scripts/ui/menu_settings.gd")
const Style = preload("res://scripts/ui/obsidian/menu.gd")
const Signs = preload("res://scripts/ui/obsidian/insignia.gd")
var _volume := HSlider.new()
var _value := Label.new()
var _screen := OptionButton.new()
var _sync := OptionButton.new()
var _cap := OptionButton.new()
var _density := OptionButton.new()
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
	_select(display,"Sincronización vertical",_sync,["Desactivada","Activada"])
	var limits := []
	for cap in Settings.CAPS:
		limits.append("%d FPS" % cap if cap > 0 else "Sin límite")
	_select(display,"Límite de cuadros",_cap,limits)
	var effects := _group("air","Ambiente")
	var rows := []
	for percent in Settings.DENSITIES:
		rows.append("%d %%" % percent if percent > 0 else "Desactivadas")
	_select(effects,"Niebla y partículas",_density,rows)
	Style.label(effects,"Regulá la niebla baja, la ceniza y la nieve de los paisajes. Las señales de combate se conservan.",Style.MUTED,15)
	_notice = Style.label(self,"",Style.MUTED,15)
	var actions := HFlowContainer.new()
	add_child(actions)
	Signs.mark(Style.button(actions,"Volver",back),"back")
	Style.button(actions,"Restablecer",_defaults)
	Style.Jade.action(Style.button(actions,"Aplicar cambios",_commit))
	_fit()
	reload()

func _fit() -> void:
	_cards.columns = 3 if _cards.size.x >= 725 else 1

func _meter(v: float) -> void:
	_value.text = "%d %%" % int(v) if v > 0 else "Silencio"

func _edited(_value_changed: float) -> void:
	if not _loading:
		Style.set_feedback(_notice,"Cambios pendientes. Al volver se descartarán los ajustes sin aplicar.")

func reload() -> void:
	_show_values(Settings.read(),Settings.read_display())
	Style.set_feedback(_notice,"Preferencias de este dispositivo · Se aplican a todos tus personajes.")

func _defaults() -> void:
	_show_values(Settings.DEFAULTS,Settings.DISPLAY_DEFAULTS)
	_edited(0)

func _show_values(audio: Dictionary, display: Dictionary) -> void:
	_loading = true
	_volume.value = audio.volume
	_meter(audio.volume)
	_screen.select(int(audio.fullscreen))
	_sync.select(int(display.vsync))
	_cap.select(Settings.CAPS.find(display.fps))
	_density.select(Settings.DENSITIES.find(display.density))
	_loading = false

func focus_first() -> void:
	_volume.grab_focus()

func _commit() -> void:
	var basic := {"volume":int(_volume.value),"fullscreen":_screen.selected == 1}
	var display := {"fps":Settings.CAPS[_cap.selected],"vsync":_sync.selected == 1,
		"density":Settings.DENSITIES[_density.selected]}
	if not Settings.write_adventure(basic,display):
		Style.set_feedback(_notice,"No se pudo guardar la configuración. Los ajustes actuales se conservan.",false,true)
		return
	Settings.apply(basic)
	Settings.apply_display(get_tree(),display)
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
