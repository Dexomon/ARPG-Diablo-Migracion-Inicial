extends VBoxContainer
## The existing preview owns the only viewport, model and camera.
signal field_opened
const Preview = preload("res://scripts/collection_view/model_preview.gd")
const Style = preload("res://scripts/ui/obsidian/skin.gd")
const CLIPS := {"idle":"En reposo","walk":"Marcha","attack":"Ataque","hit":"Impacto","dodge":"Esquiva","defeat":"Caída"}
const Registry = preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
var _registry: Registry
var _preview: Preview
var _id := ""
var _art: Label
var _toggle := Button.new()
var _tools := VBoxContainer.new()
var _playback := HBoxContainer.new()
var _clips := OptionButton.new()
var _pause := Button.new()
var _scrub := HSlider.new()
var _player: AnimationPlayer
var _length := 0.0
var _time := 0.0
var _running := false
var _drag := false

func setup(preview: Preview, art: Label) -> void:
	_preview = preview
	_art = art
	_toggle.text = "Inspeccionar modelo de campo"
	_toggle.tooltip_text = "Ver y girar la criatura con las animaciones del modelo"
	_toggle.toggle_mode = true
	_toggle.clip_text = true
	_toggle.add_theme_font_size_override("font_size",14)
	_toggle.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	Style.tab(_toggle)
	_toggle.toggled.connect(_switch_view)
	add_child(_toggle)
	add_child(_preview)
	add_child(_tools)
	_preview.mouse_force_pass_scroll_events = false
	_preview.gui_input.connect(_handle_pointer)
	_tools.add_child(_playback)
	_clips.fit_to_longest_item = false
	_clips.clip_text = true
	_clips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_clips.item_selected.connect(_play)
	_clips.tooltip_text = "Animación del modelo"
	_playback.add_child(_clips)
	Style.tab(_pause)
	_pause.pressed.connect(func(): _set_running(not _running))
	_playback.add_child(_pause)
	_scrub.min_value = 0
	_scrub.max_value = 1000
	_scrub.step = 1
	_scrub.custom_minimum_size.y = 20
	_scrub.tooltip_text = "Revisar un instante de la animación"
	_scrub.value_changed.connect(_seek)
	_tools.add_child(_scrub)
	var camera := HBoxContainer.new()
	_tools.add_child(camera)
	for pair: Array in [["Izq.",-.5,0.0],["Der.",.5,0.0],["−",0.0,-.15],["+",0.0,.15]]:
		var button := Button.new()
		button.text = pair[0]
		button.tooltip_text = "Girar" if pair[1]!=0 else "Cambiar zoom"
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		Style.tab(button)
		camera.add_child(button)
		button.pressed.connect(_preview.orbit.bind(pair[1],pair[2]))
	reset()

func reset() -> void:
	set_process(false)
	_running = false
	_player = null
	_drag = false
	_id = ""
	_clips.clear()
	_tools.hide()
	_toggle.set_pressed_no_signal(false)
	_toggle.text = "Inspeccionar modelo de campo"
	_toggle.hide()
	_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_preview.clear()
	hide()

func select_creature(id: String) -> void:
	reset()
	_id = id
	show()
	_toggle.show()
	_static_view()

func _static_view() -> void:
	_art.text = "Modelo original de Edran · vista estática" if _preview.show_creature(_id) else "Sin modelo estático · consultá la vista de campo"

func _switch_view(active: bool) -> void:
	if _id.is_empty(): return
	_set_running(false)
	_player = null
	_drag = false
	_clips.clear()
	_tools.hide()
	_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_toggle.text = "Inspeccionar modelo de campo"
	if not active:
		_static_view()
		return
	if _registry==null: _registry = Registry.new()
	if not _preview.show_field(_id,_registry):
		_toggle.set_pressed_no_signal(false)
		_static_view()
		_art.text += "\nModelo de campo no disponible."
		return
	_toggle.text = "Volver a la vista estática"
	_preview.mouse_filter = Control.MOUSE_FILTER_STOP
	_player = _preview.animator()
	_tools.show()
	field_opened.emit()
	if _player!=null:
		for action: String in CLIPS:
			for key: String in _player.get_animation_list():
				if key==action or key.ends_with("/"+action) or key.ends_with("_"+action):
					_clips.add_item(CLIPS[action])
					_clips.set_item_metadata(_clips.item_count-1,key)
					break
	_playback.visible = _clips.item_count>0
	_scrub.visible = _clips.item_count>0
	_art.text = "Arrastrá para girar · Rueda para acercar. La duración del modelo puede diferir del combate."
	if _clips.item_count>0:
		_player.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
		_player.active = true
		_clips.select(0)
		_play(0)

func _play(index: int) -> void:
	if not is_instance_valid(_player) or index<0 or index>=_clips.item_count: return
	var key := str(_clips.get_item_metadata(index))
	_length = _player.get_animation(key).length
	_time = 0.0
	_player.stop()
	_preview.restore_pose()
	_player.play(key)
	_player.seek(0.0,true)
	_scrub.set_value_no_signal(0)
	_set_running(_length>0)

func _set_running(active: bool) -> void:
	_running = active and is_instance_valid(_player) and _length>0
	_pause.text = "Pausar" if _running else "Reproducir"
	set_process(_running)

func _seek(value: float) -> void:
	if not is_instance_valid(_player): return
	_set_running(false)
	_time = _length*value/_scrub.max_value
	_player.seek(_time,true)

func _process(delta: float) -> void:
	if not is_visible_in_tree() or not is_instance_valid(_player) or not _running: return
	_time = fmod(_time+delta,_length)
	_player.seek(_time,true)
	_scrub.set_value_no_signal(_time/_length*_scrub.max_value)

func _handle_pointer(event: InputEvent) -> void:
	if not _toggle.button_pressed: return
	if event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT: _drag = event.pressed
		elif event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			_preview.orbit(0,.12 if event.button_index==MOUSE_BUTTON_WHEEL_UP else -.12)
			_preview.accept_event()
	elif event is InputEventMouseMotion and _drag:
		_drag = (event.button_mask & MOUSE_BUTTON_MASK_LEFT)!=0
		if _drag: _preview.orbit(-event.relative.x*.012,0)
