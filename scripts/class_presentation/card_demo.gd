extends Control
## Isolated UI sample only. No profiles, launch, gameplay or global options.
const Catalog := preload("res://scripts/class_presentation/catalog.gd")
const BASE := Color("#151b23")
const PANEL := Color("#212a34")
const TEXT := Color("#f0e4ca")
const MUTED := Color("#b9c1c9")
var _cards: Dictionary = {}
var _group := ButtonGroup.new()
var _portrait: TextureRect
var _name: Label
var _role: Label
var _detail: PanelContainer
var _status: Label
var _selected := ""
var _content: HBoxContainer
func _style(fill: Color, border: Color, thickness: int = 1) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color=fill
	box.border_color=border
	box.set_border_width_all(thickness)
	box.set_corner_radius_all(8)
	box.set_content_margin_all(7)
	return box
func _label(caption: String, font_size: int, color: Color = TEXT) -> Label:
	var l := Label.new()
	l.text=caption
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",color)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	return l
func _ready() -> void:
	var bg := ColorRect.new()
	bg.color=BASE
	bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	add_child(margin)
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]: margin.add_theme_constant_override("margin_"+side,20)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",12)
	margin.add_child(stack)
	var title := _label("EDRAN    /    IDENTIDAD DE CLASE",24)
	stack.add_child(title)
	stack.add_child(_label("Elegí una tarjeta para ver el retrato y el emblema de su clase.",15,MUTED))
	_content=HBoxContainer.new()
	_content.add_theme_constant_override("separation",14)
	_content.size_flags_vertical=Control.SIZE_EXPAND_FILL
	stack.add_child(_content)
	var left := GridContainer.new()
	left.columns=4
	left.add_theme_constant_override("h_separation",8)
	left.add_theme_constant_override("v_separation",8)
	left.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	left.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	_content.add_child(left)
	for row in Catalog.all():
		var card := Button.new()
		card.custom_minimum_size=Vector2(132,132)
		card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		card.toggle_mode=true
		card.button_group=_group
		card.tooltip_text=row.name+" · "+row.roleLabel
		var accent := Color(row.accent)
		card.add_theme_stylebox_override("normal",_style(PANEL,Color("#4d5964")))
		card.add_theme_stylebox_override("hover",_style(PANEL.lightened(.09),accent))
		card.add_theme_stylebox_override("pressed",_style(PANEL.lightened(.14),accent,3))
		var focus := _style(Color(0,0,0,0),TEXT,2)
		card.add_theme_stylebox_override("focus",focus)
		left.add_child(card)
		var v := VBoxContainer.new()
		v.mouse_filter=Control.MOUSE_FILTER_IGNORE
		v.add_theme_constant_override("separation",4)
		card.add_child(v)
		v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		v.offset_top=9
		v.offset_bottom=-9
		v.offset_left=5
		v.offset_right=-5
		var icon := TextureRect.new()
		icon.texture=Catalog.visual(row.id).texture
		icon.custom_minimum_size=Vector2(64,64)
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
		v.add_child(icon)
		var label := _label(row.name,17)
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(label)
		card.pressed.connect(func(): select_class(row.id))
		_cards[row.id]={"card":card,"icon":icon,"label":label}
	_detail=PanelContainer.new()
	_detail.custom_minimum_size.x=290
	_detail.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
	_detail.add_theme_stylebox_override("panel",_style(PANEL,Color("#62696d")))
	_content.add_child(_detail)
	var right := VBoxContainer.new()
	right.add_theme_constant_override("separation",8)
	_detail.add_child(right)
	_portrait=TextureRect.new()
	_portrait.custom_minimum_size=Vector2(224,224)
	_portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	_portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_portrait.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	right.add_child(_portrait)
	_name=_label("",24)
	_name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	right.add_child(_name)
	_role=_label("",17,MUTED)
	_role.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	right.add_child(_role)
	_status=_label("",14,MUTED)
	_status.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	right.add_child(_status)
	stack.add_child(_label("Vista QA · siete ilustraciones originales · no abre ni modifica partidas",14,MUTED))
	select_class("guerrero")
	_cards[_selected].card.grab_focus()
func select_class(class_id: String) -> bool:
	var row := Catalog.describe(class_id)
	if row.is_empty() or not _cards.has(class_id): return false
	_selected=class_id
	var visual := Catalog.visual(class_id,"portrait")
	_portrait.texture=visual.texture
	_name.text=row.name
	_name.add_theme_color_override("font_color",Color(row.accent))
	_role.text=row.roleLabel
	_status.text="Recurso genérico" if visual.fallback else "Ilustración de clase"
	for id in _cards: _cards[id].card.set_pressed_no_signal(id==class_id)
	return true
func inspection() -> Dictionary:
	var entries:Dictionary={}
	for id in _cards:
		var entry:Dictionary=_cards[id]
		entries[id]={"rect":entry.card.get_global_rect(),"iconRect":entry.icon.get_global_rect(),
			"labelRect":entry.label.get_global_rect(),"pressed":entry.card.button_pressed,"name":entry.label.text}
	return {"selected":_selected,"cards":entries,"portraitRect":_portrait.get_global_rect(),
		"detailRect":_detail.get_global_rect(),"name":_name.text,"role":_role.text}
