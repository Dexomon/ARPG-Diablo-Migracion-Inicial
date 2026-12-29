extends RefCounted
const Jade=preload("res://scripts/ui/obsidian/skin.gd")
const INK:=Jade.WHITE
const MUTED:=Jade.SOFT
const GOLD:=Jade.GOLD
const BG:=Jade.INK
const PANEL:=Jade.TILE
const LINE:=Color("#9e8055")

static func box(fill:Color,edge:Color,width:int=1,pad:int=8) -> StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=fill
	s.border_color=edge
	s.set_border_width_all(width)
	s.set_corner_radius_all(2)
	s.set_content_margin_all(pad)
	return s

static func theme() -> Theme:
	var t:=Jade.theme(true).duplicate() as Theme
	t.default_font_size=15
	t.set_color("font_color","Label",INK)
	for state in ["font_color","font_hover_color","font_pressed_color","font_focus_color"]: t.set_color(state,"Button",INK)
	t.set_color("font_disabled_color","Button",Color("#89949b"))
	t.set_stylebox("normal","Button",Jade.plate(Jade.KEY,15,9,6))
	t.set_stylebox("hover","Button",box(Color("#293b45"),GOLD,1,6))
	t.set_stylebox("pressed","Button",box(Color("#384443"),GOLD,2,6))
	t.set_stylebox("disabled","Button",box(Color("#17212a"),Color("#34424b"),1,6))
	t.set_stylebox("focus","Button",box(Color.TRANSPARENT,Color("#f6e5bb"),2,6))
	t.set_stylebox("panel","PanelContainer",box(PANEL,LINE))
	return t

static func label(parent:Node,caption:String,sz:int=15,color:Color=INK,wrap:bool=false) -> Label:
	var l:=Label.new()
	l.text=caption
	l.add_theme_font_size_override("font_size",sz)
	l.add_theme_color_override("font_color",color)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	if wrap: l.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	else:
		l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		l.clip_text=true
	parent.add_child(l)
	return l

static func button(parent:Node,caption:String,action:Callable) -> Button:
	var b:=Button.new()
	b.text=caption
	b.custom_minimum_size.y=38
	b.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	b.pressed.connect(action)
	parent.add_child(b)
	return b

static func portrait(parent:Node,side:int) -> TextureRect:
	var pic:=TextureRect.new()
	pic.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	pic.custom_minimum_size=Vector2(side,side)
	pic.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(pic)
	return pic
