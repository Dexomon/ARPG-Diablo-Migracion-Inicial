extends PanelContainer
## Optional compact view; caller owns placement, not a global HUD.
const Feedback := preload("res://scripts/ui_feedback_view/ui_feedback.gd")
const TONES := {"neutral":Color("#b6c5d1"),"success":Color("#adcfa1"),"warning":Color("#f2b77b"),"objective":Color("#e5cb8c")}
var _symbol: Label
var _message: Label
var _source: Node
var _surface: StyleBoxFlat
var _content: HBoxContainer
func _ready() -> void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	custom_minimum_size.y=50
	_surface=StyleBoxFlat.new()
	_surface.bg_color=Color("#1b2530")
	_surface.border_color=TONES.neutral
	_surface.set_border_width_all(1)
	_surface.set_corner_radius_all(8)
	_surface.set_content_margin_all(10)
	add_theme_stylebox_override("panel",_surface)
	_content=HBoxContainer.new()
	_content.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_content.add_theme_constant_override("separation",9)
	add_child(_content)
	_symbol=Label.new()
	_symbol.custom_minimum_size.x=32
	_symbol.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	_symbol.add_theme_font_size_override("font_size",23)
	_symbol.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_content.add_child(_symbol)
	_message=Label.new()
	_message.add_theme_font_size_override("font_size",16)
	_message.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	_message.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	_message.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_content.add_child(_message)
	apply_notice({"active":false})
func bind(source: Node) -> bool:
	if not is_node_ready(): return false
	if source!=null and (not is_instance_valid(source) or not source is Feedback): return false
	if is_instance_valid(_source) and _source.notice_changed.is_connected(apply_notice): _source.notice_changed.disconnect(apply_notice)
	_source=source
	if is_instance_valid(_source):
		_source.notice_changed.connect(apply_notice)
		apply_notice(_source.notice())
	else: apply_notice({"active":false})
	return true
func apply_notice(data: Dictionary) -> void:
	if not is_node_ready(): return
	var active: bool=data.get("active",false)==true
	var tone: Color=TONES.get(data.get("tone","neutral"),TONES.neutral)
	_surface.border_color=tone if active else Color("#44515e")
	_symbol.text=str(data.get("symbol","")) if active else "—"
	_message.text=str(data.get("message","")) if active else "Sin avisos"
	_symbol.add_theme_color_override("font_color",tone)
	_message.add_theme_color_override("font_color",tone)
	# Only a subtle alpha/inside margin, no camera/flash; reduced motion yields fixed values.
	modulate.a=clampf(float(data.get("opacity",1)),.75,1) if active else 1.0
	_surface.content_margin_left=10+clampf(float(data.get("offsetPx",0)),0,5) if active else 10
func inspection() -> Dictionary:
	return {"text":_message.text,"symbol":_symbol.text,"opacity":modulate.a,"rect":get_global_rect(),"inset":_surface.content_margin_left}
