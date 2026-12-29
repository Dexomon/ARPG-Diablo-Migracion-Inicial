extends RefCounted
const Signs = preload("res://scripts/ui/obsidian/insignia.gd")
## Local to in-game menus. No project theme, tree traversal or global CanvasLayer.
const LANDSCAPE = preload("res://assets/edran_obsidian_c/citadel.png")
const DISPLAY = preload("res://assets/edran_obsidian_c/LiberationSerif-Bold.ttf")
const BOLD = preload("res://assets/edran_obsidian_c/LiberationSans-Bold.ttf")
const WHITE := Color("#fffdf5")
const SOFT := Color("#c3d4ce")
const GOLD := Color("#ffda87")
const JADE := Color("#91edbf")
const RED := Color("#ffaaa0")
const INK := Color("#08120f")
const TILE := Color("#0a1715df")
const GLASS := Color("#081412ab")
const LINE := Color("#829c9370")
const SELECTED := Color("#344534")
const CLEAR := Color.TRANSPARENT
const RIM = preload("res://assets/edran_149a/rim.svg")
const ARCH = preload("res://assets/edran_149a/arch.svg")
const KEY = preload("res://assets/edran_149a/key.svg")
static var _rim: StyleBoxTexture
static var _themes := {}
static var _veil: GradientTexture2D

static func box(fill: Color, edge: Color = LINE, pad: int = 10, width: int = 1) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(width)
	s.set_corner_radius_all(2)
	s.set_content_margin_all(pad)
	return s

static func _band(fill: Color, edge: Color, pad: int, height: int = 2) -> StyleBoxFlat:
	var s := box(fill, edge, pad, 0)
	s.border_width_bottom = height
	return s

static func _gradient(stops: PackedColorArray, vertical: bool) -> GradientTexture2D:
	var texture := GradientTexture2D.new()
	texture.gradient = Gradient.new()
	texture.gradient.set_color(0,stops[0])
	texture.gradient.set_color(1,stops[2])
	texture.gradient.add_point(.5,stops[1])
	texture.width = 2 if vertical else 256
	texture.height = 256 if vertical else 2
	texture.fill_to = Vector2.DOWN if vertical else Vector2.RIGHT
	return texture

static func _gold_button(stops: PackedColorArray) -> StyleBoxTexture:
	var face := StyleBoxTexture.new()
	face.texture = _gradient(stops, true)
	face.set_content_margin_all(9)
	face.content_margin_left = 18
	face.content_margin_right = 18
	return face

# El corte de las esquinas no altera el área mínima ni la zona que recibe clics.
static func plate(texture: Texture2D, side: int, cap: int, pad: int, tint: Color = Color.WHITE) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = texture
	style.modulate_color = tint
	style.set_texture_margin(SIDE_LEFT,side)
	style.set_texture_margin(SIDE_RIGHT,side)
	style.set_texture_margin(SIDE_TOP,cap)
	style.set_texture_margin(SIDE_BOTTOM,cap)
	style.set_content_margin_all(pad)
	return style

static func frame(surface: Control) -> void:
	if _rim == null:
		_rim = plate(RIM,74,74,0)
		_rim.draw_center = false
	_rim.draw(surface.get_canvas_item(),Rect2(Vector2.ZERO,surface.size))

static func plaque(title: Label, pixels: int = 30) -> void:
	heading(title,pixels)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.clip_text = true
	title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title.add_theme_color_override("font_color",GOLD)
	title.add_theme_stylebox_override("normal",plate(ARCH,80,7,0))
	title.resized.connect(_fit_title.bind(title))
	_fit_title(title)

static func _fit_title(title: Label) -> void:
	# No comprimir las alas sobre títulos largos o traducidos.
	var style := title.get_theme_stylebox("normal") as StyleBoxTexture
	if style == null: return
	var glyphs := title.get_theme_font("font").get_string_size(title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,title.get_theme_font_size("font_size")).x
	var wings := clampi(int((title.size.x-glyphs)*.5)-6,0,80)
	style.texture = ARCH if wings >= 80 else KEY
	var margin := 80 if wings >= 80 else 15
	style.set_texture_margin(SIDE_LEFT,margin)
	style.set_texture_margin(SIDE_RIGHT,margin)

static func _buttons(t: Theme, pad: int) -> void:
	for kind in ["Button", "OptionButton", "CheckButton", "CheckBox"]:
		var plain: bool = kind in ["CheckButton","CheckBox"]
		t.set_stylebox("normal", kind, box(CLEAR,CLEAR,pad) if plain else plate(KEY,15,9,pad))
		t.set_stylebox("hover", kind, plate(KEY,15,9,pad,Color(1.55,1.55,1.35)))
		t.set_stylebox("pressed", kind, _band(SELECTED, GOLD, pad))
		t.set_stylebox("hover_pressed", kind, _band(SELECTED, GOLD, pad, 3))
		t.set_stylebox("disabled", kind, box(Color("#0b1514c9"), Color("#34413c"), pad))
		t.set_stylebox("focus", kind, box(CLEAR, GOLD, pad, 2))
		for state in ["font_color","font_focus_color","font_hover_color"]:
			t.set_color(state, kind, WHITE)
		t.set_color("font_pressed_color", kind, GOLD)
		t.set_color("font_hover_pressed_color", kind, GOLD)
		t.set_color("font_disabled_color", kind, Color("#9badab"))
		t.set_font("font", kind, BOLD)
	t.set_type_variation("ObsidianAction","Button")
	t.set_stylebox("normal","ObsidianAction",_gold_button(PackedColorArray([
		Color("#ffeab3"), Color("#f7d383"), Color("#dfae55")])))
	t.set_stylebox("hover","ObsidianAction",_gold_button(PackedColorArray([
		Color("#fff8e2"), Color("#ffe69c"), Color("#f6cb74")])))
	var pressed := box(Color("#d4ac61"),WHITE,9)
	pressed.content_margin_left = 18
	pressed.content_margin_right = 18
	t.set_stylebox("pressed","ObsidianAction",pressed)
	t.set_stylebox("hover_pressed","ObsidianAction",pressed)
	t.set_stylebox("focus","ObsidianAction",box(CLEAR,INK,9,3))
	for key in ["font_color","font_focus_color","font_hover_color","font_pressed_color","font_hover_pressed_color"]:
		t.set_color(key,"ObsidianAction",INK)
	t.set_type_variation("ObsidianTab","Button")
	t.set_stylebox("normal","ObsidianTab",plate(KEY,15,9,8,Color("#b1bcae")))
	t.set_stylebox("hover","ObsidianTab",_band(GLASS, WHITE, 8))
	t.set_stylebox("pressed","ObsidianTab",_band(SELECTED, GOLD, 8, 3))
	t.set_stylebox("hover_pressed","ObsidianTab",_band(SELECTED, GOLD, 8, 3))
	t.set_color("font_color","ObsidianTab",SOFT)
	t.set_type_variation("ObsidianClose","Button")
	t.set_stylebox("normal","ObsidianClose",box(Color("#361f1b"),Color("#ae804b"),8))
	t.set_stylebox("hover","ObsidianClose",box(Color("#593126"),GOLD,8))

static func theme(compact: bool = false) -> Theme:
	if _themes.has(compact):
		return _themes[compact]
	var t := Theme.new()
	t.default_font_size = 15 if compact else 16
	var pad := 6 if compact else 9
	_buttons(t,pad)
	for kind in ["HScrollBar","VScrollBar"]:
		t.set_stylebox("scroll",kind,box(INK,LINE,5))
		t.set_stylebox("scroll_focus",kind,box(INK,GOLD,5))
		t.set_stylebox("grabber",kind,box(Color("#876a43"),Color("#c9a568"),5))
		t.set_stylebox("grabber_highlight",kind,box(SELECTED,GOLD,5))
		t.set_stylebox("grabber_pressed",kind,box(GOLD,WHITE,5))
	t.set_stylebox("slider","HSlider",box(INK,LINE,4))
	t.set_stylebox("grabber_area","HSlider",box(Color("#449573"),JADE,3))
	t.set_stylebox("grabber_area_highlight","HSlider",box(Color("#b7965b"),GOLD,3))
	for key in ["grabber","grabber_highlight"]:
		t.set_icon(key,"HSlider",preload("res://assets/edran_obsidian_c/slider.svg"))
	t.set_stylebox("panel","PanelContainer",box(GLASS,LINE,pad))
	t.set_color("font_color","Label",Color("#e4e4df"))
	t.set_color("font_shadow_color","Label",Color("#020b09e6"))
	t.set_constant("shadow_offset_x","Label",0)
	t.set_constant("shadow_offset_y","Label",1)
	t.set_color("default_color","RichTextLabel",WHITE)
	t.set_color("font_color","LineEdit",WHITE)
	t.set_color("font_placeholder_color","LineEdit",SOFT)
	t.set_color("caret_color","LineEdit",GOLD)
	t.set_color("selection_color","LineEdit",SELECTED)
	t.set_stylebox("normal","LineEdit",_band(TILE,LINE,8,1))
	t.set_stylebox("focus","LineEdit",_band(CLEAR,GOLD,8))
	t.set_stylebox("panel","PopupMenu",box(INK,LINE,7))
	t.set_stylebox("hover","PopupMenu",box(SELECTED,GOLD,6))
	t.set_color("font_color","PopupMenu",WHITE)
	t.set_color("font_hover_color","PopupMenu",GOLD)
	t.set_constant("v_separation","PopupMenu",12)
	t.set_stylebox("panel","AcceptDialog",box(INK,LINE,14))
	t.set_stylebox("panel","TooltipPanel",box(INK,GOLD,8))
	t.set_color("font_color","TooltipLabel",WHITE)
	for kind in ["HSeparator","VSeparator"]:
		var line := StyleBoxLine.new()
		line.color = LINE
		line.vertical = kind == "VSeparator"
		line.thickness = 1
		t.set_stylebox("separator",kind,line)
	t.set_stylebox("panel","ItemList",box(Color("#07100e90"),LINE,6))
	t.set_stylebox("focus","ItemList",box(CLEAR,GOLD,6,1))
	for state in ["selected","selected_focus","hovered_selected","hovered_selected_focus"]:
		t.set_stylebox(state,"ItemList",box(SELECTED,GOLD,4,2))
	t.set_stylebox("hovered","ItemList",box(Color("#213c36"),SOFT,4))
	t.set_color("font_color","ItemList",WHITE)
	t.set_color("font_selected_color","ItemList",WHITE)
	t.set_color("font_hovered_color","ItemList",GOLD)
	t.set_constant("v_separation","ItemList",8 if compact else 14)
	t.set_constant("h_separation","ItemList",8)
	t.set_constant("icon_margin","ItemList",6)
	t.set_stylebox("panel","TabContainer",box(GLASS,CLEAR,10,0))
	for kind in ["TabBar","TabContainer"]:
		t.set_stylebox("tab_selected",kind,_band(SELECTED,GOLD,9,3))
		t.set_stylebox("tab_unselected",kind,plate(KEY,15,9,9,Color("#bec8ba")))
		t.set_stylebox("tab_hovered",kind,_band(GLASS,WHITE,9))
		t.set_color("font_selected_color",kind,GOLD)
		t.set_color("font_unselected_color",kind,SOFT)
		t.set_color("font_hovered_color",kind,WHITE)
		t.set_font("font",kind,BOLD)
	for kind in ["VBoxContainer","HBoxContainer"]:
		t.set_constant("separation",kind,5 if compact else 9)
	for key in ["h_separation","v_separation"]:
		t.set_constant(key,"GridContainer",5 if compact else 9)
	t.set_stylebox("background","ProgressBar",box(TILE,LINE,0))
	t.set_stylebox("fill","ProgressBar",box(JADE,CLEAR,0,0))
	_themes[compact] = t
	return t

## Draw behind the children, preserving existing parentage, tab order and input.
## Each drawing uses the same imported texture, cropped without distortion.
static func landscape(surface: Control) -> void:
	var area := surface.size
	if area.x <= 0 or area.y <= 0:
		return
	var full: Vector2 = LANDSCAPE.get_size()
	var crop := area / maxf(area.x/full.x, area.y/full.y)
	var source := Rect2((full-crop)*Vector2(.62,.08),crop)
	surface.draw_texture_rect_region(LANDSCAPE,Rect2(Vector2.ZERO,area),source)
	if _veil == null:
		_veil = _gradient(PackedColorArray([
			Color("#020b09ad"),Color("#03100c98"),Color("#020a09a3")]),false)
	surface.draw_texture_rect(_veil,Rect2(Vector2.ZERO,area),false)
	frame(surface)

static func mount(surface: PanelContainer, padding: int = 18, compact: bool = false) -> void:
	surface.theme = theme(compact)
	surface.add_theme_stylebox_override("panel",box(CLEAR,CLEAR,padding,0))
	if not surface.has_meta(&"_obsidian_draw"):
		var draw_art: Callable = landscape.bind(surface)
		surface.set_meta(&"_obsidian_draw",draw_art)
		surface.draw.connect(draw_art)
		surface.queue_redraw()

static func restore(surface: PanelContainer, previous: Theme, panel: StyleBox) -> void:
	if surface.has_meta(&"_obsidian_draw"):
		var draw_art: Callable = surface.get_meta(&"_obsidian_draw")
		surface.draw.disconnect(draw_art)
		surface.remove_meta(&"_obsidian_draw")
	surface.theme = previous
	surface.add_theme_stylebox_override("panel",panel)
	surface.queue_redraw()

static func selection(tile: Button) -> void:
	tile.add_theme_stylebox_override("normal",box(SELECTED,GOLD,3))
	tile.draw.connect(_corners.bind(tile))

static func _corners(tile: Button) -> void:
	var span := minf(12,minf(tile.size.x,tile.size.y)*.22)
	for x in [-1,1]:
		for y in [-1,1]:
			var p := Vector2(2 if x>0 else tile.size.x-2,2 if y>0 else tile.size.y-2)
			tile.draw_line(p,p+Vector2(x*span,0),GOLD,3)
			tile.draw_line(p,p+Vector2(0,y*span),GOLD,3)

static func heading(title: Label, pixels: int = 36) -> void:
	title.add_theme_font_override("font",DISPLAY)
	title.add_theme_font_size_override("font_size",pixels)
	title.add_theme_color_override("font_color",WHITE)
	title.add_theme_color_override("font_shadow_color",Color("#000000dc"))
	title.add_theme_constant_override("shadow_offset_y",2)

# Keep the label and the close button at their public child indices.
static func illustrate(title: Label, key: String) -> TextureRect:
	var padding := StyleBoxEmpty.new()
	padding.content_margin_left = 46
	title.add_theme_stylebox_override("normal",padding)
	var art := Signs.emblem(title,key,36)
	art.set_anchors_and_offsets_preset(Control.PRESET_CENTER_LEFT,Control.PRESET_MODE_MINSIZE)
	return art

static func action(button: Button) -> void:
	button.theme_type_variation = &"ObsidianAction"

static func tab(button: Button) -> void:
	button.theme_type_variation = &"ObsidianTab"

static func close(button: Button) -> void:
	button.theme_type_variation = &"ObsidianClose"
