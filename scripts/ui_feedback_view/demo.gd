extends Control
## UI-only fixture. No game, profile, AudioServer changes or real rewards.
const Feedback := preload("res://scripts/ui_feedback_view/ui_feedback.gd")
const Notice := preload("res://scripts/ui_feedback_view/notice_view.gd")
var feedback: Node
var notice_view: PanelContainer
var _clock:=0
var _sequence:=0
var _revision:=0
var _prox:=""
var _buttons: Array[Button]=[]
var _state: Label
var _toggle_proximity: CheckButton
var _objective: Button
var _mute: CheckButton
var _motion: CheckButton
var _ui: HSlider
func _ready() -> void:
	process_mode=Node.PROCESS_MODE_ALWAYS
	feedback=Feedback.new()
	feedback.simulate_playback=DisplayServer.get_name()=="headless"
	add_child(feedback)
	var bg:=ColorRect.new()
	bg.color=Color("#151b23")
	bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin:=MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+side,22)
	var stack:=VBoxContainer.new()
	stack.add_theme_constant_override("separation",12)
	margin.add_child(stack)
	var title:=Label.new()
	title.text="EDRAN    /    SEÑALES DE INTERFAZ"
	title.add_theme_font_size_override("font_size",24)
	title.add_theme_color_override("font_color",Color("#f0e4ca"))
	stack.add_child(title)
	var note:=Label.new()
	note.text="Laboratorio de presentación — acciones simuladas, sin modificar la partida."
	note.add_theme_font_size_override("font_size",15)
	stack.add_child(note)
	var columns:=HBoxContainer.new()
	columns.add_theme_constant_override("separation",21)
	columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
	stack.add_child(columns)
	var actions:=VBoxContainer.new()
	actions.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	actions.add_theme_constant_override("separation",8)
	columns.add_child(actions)
	var heading:=Label.new()
	heading.text="ACCIONES"
	actions.add_child(heading)
	var grid:=GridContainer.new()
	grid.columns=2
	grid.add_theme_constant_override("h_separation",8)
	grid.add_theme_constant_override("v_separation",8)
	actions.add_child(grid)
	var labels:=["Abrir menú","Cerrar menú","Cambiar sección","Equipar (fixture)","Confirmar","Denegar"]
	for i in range(Feedback.ACTIONS.size()):
		var kind: String=Feedback.ACTIONS[i]
		var button:=Button.new()
		button.text=labels[i]
		button.custom_minimum_size=Vector2(172,48)
		button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		grid.add_child(button)
		button.pressed.connect(func(): fire(kind))
		_buttons.append(button)
	_toggle_proximity=CheckButton.new()
	_toggle_proximity.text="Punto de interés cercano"
	_toggle_proximity.custom_minimum_size.y=38
	actions.add_child(_toggle_proximity)
	_toggle_proximity.toggled.connect(func(on): context(on,false))
	_buttons.append(_toggle_proximity)
	_objective=Button.new()
	_objective.text="Actualizar objetivo (fixture)"
	_objective.custom_minimum_size.y=42
	actions.add_child(_objective)
	_objective.pressed.connect(func(): context(not _prox.is_empty(),true))
	_buttons.append(_objective)
	var right:=VBoxContainer.new()
	right.custom_minimum_size.x=340
	right.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation",12)
	columns.add_child(right)
	var label:=Label.new()
	label.text="AVISO ACTUAL"
	right.add_child(label)
	notice_view=Notice.new()
	right.add_child(notice_view)
	notice_view.bind(feedback)
	_mute=CheckButton.new()
	_mute.text="Silenciar interfaz"
	right.add_child(_mute)
	_mute.toggled.connect(func(on): feedback.configure({"muted":on}))
	_buttons.append(_mute)
	_motion=CheckButton.new()
	_motion.text="Reducir movimiento"
	right.add_child(_motion)
	_motion.toggled.connect(func(on): feedback.configure({"reducedMotion":on}))
	_buttons.append(_motion)
	var volume:=Label.new()
	volume.text="Volumen UI · 65%"
	right.add_child(volume)
	_ui=HSlider.new()
	_ui.min_value=0
	_ui.max_value=1
	_ui.step=.05
	_ui.value=.65
	_ui.custom_minimum_size.y=32
	right.add_child(_ui)
	_ui.value_changed.connect(func(v):
		feedback.configure({"ui":v})
		volume.text="Volumen UI · %d%%"%roundi(v*100))
	_state=Label.new()
	_state.text=""
	_state.add_theme_font_size_override("font_size",14)
	right.add_child(_state)
	feedback.set_context({"nowMs":0,"objectiveId":"fixture/objetivo","objectiveRevision":0,"proximityId":""})
	_update_summary()
func _process(delta: float) -> void:
	step(_clock+maxi(1,roundi(delta*1000)))
func step(now: int) -> void:
	if now<_clock: return
	_clock=now
	feedback.advance(_clock)
	_update_summary()
func fire(kind: String) -> bool:
	_sequence+=1
	var ok:bool=feedback.consume({"id":"fixture/%d"%_sequence,"kind":kind,"nowMs":_clock})
	_update_summary()
	return ok
func context(near: bool, objective_change: bool) -> bool:
	_prox="fixture/sitio" if near else ""
	if objective_change: _revision+=1
	var ok:bool=feedback.set_context({"nowMs":_clock,"objectiveId":"fixture/objetivo","objectiveRevision":_revision,"proximityId":_prox,
		"proximityLabel":"Punto de interés cercano","objectiveLabel":"Objetivo actualizado"})
	_update_summary()
	return ok
func _update_summary() -> void:
	var s:Dictionary=feedback.inspection()
	_state.text="Voces: %d/%d    ·    avisos sonoros: %d\nOmitidos por repetición: %d"%[s.voices,s.effectiveMaxVoices,s.played,s.throttled+s.duplicates]
func inspection() -> Dictionary:
	return {"buttonRects":_buttons.map(func(b):return b.get_global_rect()),"notice":notice_view.inspection(),
		"feedback":feedback.inspection(),"sliderRect":_ui.get_global_rect()}
