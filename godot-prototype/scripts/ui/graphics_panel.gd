extends VBoxContainer
## Shared draft editor. Only the enclosing options page can save or apply it.
signal edited(values: Dictionary)
const Settings = preload("res://scripts/ui/menu_settings.gd")
const Graphics = preload("res://scripts/landscapes_c/graphics.gd")
const Base = preload("res://scripts/ui/secondary_menu_style.gd")
const FIELDS := {
	"Pantalla 3D":{"scale":"Resolución interna","msaa":"Suavizado de bordes","fps":"Límite de cuadros","vsync":"Sincronización vertical"},
	"Efectos del mundo":{"shadows":"Sombras del sol","relief":"Relieve de texturas","fog":"Niebla de distancia","density":"Partículas ambientales","flashes":"Destellos de habilidades"},
	"Posprocesado":{"bloom":"Resplandor (bloom)","brightness":"Brillo","contrast":"Contraste","saturation":"Saturación"}
}
var _preset := OptionButton.new()
var _grid := GridContainer.new()
var _pickers := {}
var _choices := {}
var _hint: Label
var _values := {}

func build(values: Dictionary, editable: bool = true, style: Variant = Base) -> void:
	name = "GraphicsPanel"
	var head := HBoxContainer.new()
	add_child(head)
	var title: Label = style.label(head,"Calidad gráfica",style.ACCENT,19)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(_preset)
	_preset.custom_minimum_size = Vector2(190,44)
	_preset.disabled = not editable
	for profile in Graphics.PRESETS:
		_preset.add_item(profile)
	_preset.add_item("Personalizado")
	_preset.set_item_disabled(_preset.item_count-1,true)
	_preset.item_selected.connect(_choose_preset)
	_hint = style.label(self,"",style.MUTED,15)
	add_child(_grid)
	_grid.resized.connect(_fit)
	_grid.add_theme_constant_override("h_separation",10)
	_choices = Graphics.VALUES.merged({"fps":Settings.CAPS,"vsync":[false,true],"density":Settings.DENSITIES})
	for section in FIELDS:
		var box: VBoxContainer = style.section(_grid,section)
		for key in FIELDS[section]:
			var caption: String = FIELDS[section][key]
			style.label(box,caption,style.MUTED,15)
			var button := OptionButton.new()
			button.name = key
			button.tooltip_text = caption
			button.custom_minimum_size.y = 44
			button.disabled = not editable
			for option in _choices[key]:
				button.add_item(_caption(key,option))
			box.add_child(button)
			button.item_selected.connect(_choose.bind(key))
			_pickers[key] = button
	if "--no-bloom" in OS.get_cmdline_user_args():
		_pickers.bloom.disabled = true
		style.label(self,"El inicio con --no-bloom mantiene apagado el resplandor.",style.ACCENT,15)
	_fit()
	load_values(values)

func _fit() -> void:
	_grid.columns = 3 if _grid.size.x >= 760 else 1

func _caption(key: String, value: Variant) -> String:
	if value is bool: return "Sí" if value else "No"
	if key == "fps": return "%d FPS" % value if value else "Sin límite"
	if key == "msaa": return "MSAA ×%d" % value if value else "Desactivado"
	if key == "scale" and value == 100: return "100 % · Nativa"
	if value == 0 and key != "saturation": return "Desactivado"
	return "%d %%" % value

func load_values(values: Dictionary) -> void:
	_values = values.duplicate()
	for key in _pickers:
		_pickers[key].select(_choices[key].find(_values[key]))
	_refresh()

func _refresh() -> void:
	var selected := Graphics.PRESETS.size()
	for profile in Graphics.PRESETS:
		var patch: Dictionary = Graphics.PRESETS[profile]
		if patch.keys().all(func(key): return _values[key] == patch[key]):
			selected = Graphics.PRESETS.keys().find(profile)
			break
	_preset.select(selected)
	if _values.scale > 100 or _values.msaa >= 4:
		_hint.text = "Alta carga gráfica. Bajá la resolución o el suavizado si la imagen pierde fluidez."
	else:
		_hint.text = "La escala afecta al mundo 3D. El HUD, los textos y las señales de peligro se conservan."

func _choose_preset(index: int) -> void:
	if index < 0 or index >= Graphics.PRESETS.size(): return
	load_values(_values.merged(Graphics.PRESETS[Graphics.PRESETS.keys()[index]],true))
	edited.emit(values())

func _choose(index: int, key: String) -> void:
	_values[key] = _choices[key][index]
	_refresh()
	edited.emit(values())

func values() -> Dictionary:
	return _values.duplicate()
