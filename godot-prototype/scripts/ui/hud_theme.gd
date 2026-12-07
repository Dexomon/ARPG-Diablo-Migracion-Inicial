extends RefCounted
## Presentation only; no gameplay authority.
const INK := Color("#111820")
const PANEL := Color("#1c2731")
const BRONZE := Color("#c9aa75")
const TEXT := Color("#e4e4df")
const MUTED := Color("#a0aeb5")

static func frame(color: Color = PANEL, edge: Color = Color("#665b46"), padding: int = 10) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(5)
	box.content_margin_left = padding
	box.content_margin_right = padding
	box.content_margin_top = padding
	box.content_margin_bottom = padding
	return box

static func theme() -> Theme:
	var result := Theme.new()
	result.default_font_size = 15
	result.set_stylebox("panel","PanelContainer",frame())
	result.set_color("font_color","Label",TEXT)
	result.set_color("font_color","Button",TEXT)
	result.set_color("font_hover_color","Button",BRONZE)
	result.set_color("font_pressed_color","Button",BRONZE)
	result.set_stylebox("normal","Button",frame(INK,Color("#4b5660"),6))
	result.set_stylebox("hover","Button",frame(PANEL,BRONZE,6))
	result.set_stylebox("pressed","Button",frame(Color("#39413e"),BRONZE,6))
	result.set_stylebox("disabled","Button",frame(Color("#171d22"),Color("#30383e"),6))
	result.set_stylebox("focus","Button",frame(Color(0,0,0,0),BRONZE,3))
	return result

static func label(value: String, size: int = 15, color: Color = TEXT) -> Label:
	var control := Label.new()
	control.text = value
	control.add_theme_font_size_override("font_size",size)
	control.add_theme_color_override("font_color",color)
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return control

static func bar(color: Color, dimensions: Vector2) -> ProgressBar:
	var control := ProgressBar.new()
	control.custom_minimum_size = dimensions
	control.show_percentage = false
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.add_theme_stylebox_override("background",frame(INK,Color("#4b5660"),0))
	control.add_theme_stylebox_override("fill",frame(color,color,0))
	return control

## Full-rectangle anchors avoid the minimum-size/preset drift of CENTER anchors.
static func fit_centered(panel: Control, maximum: Vector2) -> void:
	var screen := panel.get_viewport().get_visible_rect().size
	var inset := (screen - Vector2(minf(maximum.x,screen.x-24),minf(maximum.y,screen.y-24)))*.5
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.offset_left = inset.x
	panel.offset_right = -inset.x
	panel.offset_top = inset.y
	panel.offset_bottom = -inset.y
