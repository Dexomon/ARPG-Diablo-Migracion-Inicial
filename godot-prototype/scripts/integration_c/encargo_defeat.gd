extends CanvasLayer
## Modal input is held by Arena's existing pause owner. No automatic choice.
const Jade = preload("res://scripts/ui/obsidian/skin.gd")
signal chosen(here: bool)
var panel: Control
var _card: PanelContainer
var _cost: Label
var _note: Label
var _here: Button
var _home: Button
var _lock := false

class Sigil extends Control:
	func _draw() -> void:
		var ink := Color("dcaa60")
		var center := size*.5
		for s in [-1,1]:
			for layer in 3:
				var a := center+Vector2(s*(22+layer*5),3-layer*5)
				draw_line(a,a+Vector2(s*(46+layer*18),-7),ink,1.3,true)
			draw_line(center+Vector2(0,23),center+Vector2(s*18,0),ink,2,true)
			draw_line(center+Vector2(s*18,0),center-Vector2(0,23),ink,2,true)
		draw_arc(center,24,0,TAU,48,Color("9d6e48"),1.5,true)
		draw_colored_polygon(PackedVector2Array([center+Vector2(0,-14),center+Vector2(7,2),
			center+Vector2(0,14),center+Vector2(-7,2)]),Color("cb5744"))

func _label(parent: Control, caption: String, tint: Color, pixels: int) -> Label:
	var label := Label.new()
	parent.add_child(label)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_color_override("font_color",tint)
	label.add_theme_font_size_override("font_size",pixels)
	label.text = caption
	return label

func _option(parent: Control, here: bool) -> Button:
	var button := Button.new()
	parent.add_child(button)
	button.custom_minimum_size.y = 48
	button.add_theme_font_size_override("font_size",18)
	button.add_theme_stylebox_override("normal",Jade.box(Color("482426") if here else Color("18382e"),Color("ae8548"),10))
	button.add_theme_stylebox_override("focus",Jade.box(Color.TRANSPARENT,Jade.GOLD,8,2))
	button.pressed.connect(_choose.bind(here))
	return button

func _ready() -> void:
	layer = 85
	process_mode = Node.PROCESS_MODE_ALWAYS
	var veil := ColorRect.new()
	panel = veil
	add_child(panel)
	veil.color = Color("0c070adf")
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	panel.hide()
	var scroll := ScrollContainer.new()
	panel.add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	var center := CenterContainer.new()
	scroll.add_child(center)
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_card = PanelContainer.new()
	center.add_child(_card)
	_card.theme = Jade.theme(true)
	_card.add_theme_stylebox_override("panel",Jade.box(Color("101a19"),Color("be9257"),20,2))
	var column := VBoxContainer.new()
	_card.add_child(column)
	column.add_theme_constant_override("separation",10)
	var sigil := Sigil.new()
	column.add_child(sigil)
	sigil.custom_minimum_size.y = 52
	var title := _label(column,"Has caído",Color("ffc39c"),40)
	title.add_theme_font_override("font",Jade.DISPLAY)
	_label(column,"Elegí dónde volver a la vida",Jade.SOFT,17)
	_here = _option(column,true)
	_here.text = "Revivir aquí"
	_cost = _label(column,"",Jade.GOLD,16)
	_home = _option(column,false)
	_note = _label(column,"",Jade.SOFT,16)
	panel.resized.connect(_fit)
	_fit()

func _fit() -> void:
	_card.custom_minimum_size.x = clampf(get_viewport().get_visible_rect().size.x-40,260,520)

func present(offer: Dictionary, refuge: bool) -> void:
	_lock = false
	_here.disabled = not offer.has("after")
	if _here.disabled:
		_cost.text = offer.reason
	else:
		_cost.text = "−%d de durabilidad en cada pieza equipada (%d)\nPieza más gastada  ·  %d → %d / 100"%[
			offer.cost,offer.count,offer.minimum,offer.minimum-offer.cost]
	_home.text = "Revivir en el Refugio" if refuge else "Volver al entrenamiento"
	_note.text = "Sin desgaste. Conservás lo recogido y dejás atrás lo que quedó en el suelo."
	panel.show()
	_fit()
	_home.grab_focus.call_deferred()

func failed(message: String) -> void:
	_note.text = message
	_lock = false

func _choose(here: bool) -> void:
	if _lock or not panel.visible or (here and _here.disabled):
		return
	_lock = true
	chosen.emit(here)
