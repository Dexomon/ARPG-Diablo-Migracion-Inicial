extends Control
## Transición de portada. Vive con TitleRouter y no escribe datos de sesión.
const Jade = preload("res://scripts/ui/obsidian/skin.gd")

func _ready() -> void:
	name = "Arrival"
	mouse_filter = Control.MOUSE_FILTER_STOP
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var footer := VBoxContainer.new()
	add_child(footer)
	footer.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	footer.anchor_left = .09
	footer.anchor_right = .91
	footer.offset_top = -155
	footer.offset_bottom = -28
	footer.add_theme_constant_override("separation",10)
	var tip := Label.new()
	tip.text = "Las piedras de tránsito conectan los pueblos y los refugios que descubriste."
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tip.add_theme_color_override("font_color",Jade.SOFT)
	tip.add_theme_font_override("font",Jade.BOLD)
	footer.add_child(tip)
	var destination := Label.new()
	destination.text = "Refugio de Edran"
	destination.custom_minimum_size.y = 50
	Jade.plaque(destination,34)
	footer.add_child(destination)
	var status := Label.new()
	status.text = "Preparando la partida…"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_color_override("font_color",Jade.JADE)
	footer.add_child(status)

func _draw() -> void:
	if size.x <= 0 or size.y <= 0: return
	var full := Jade.LANDSCAPE.get_size()
	var crop := size / maxf(size.x/full.x,size.y/full.y)
	draw_texture_rect_region(Jade.LANDSCAPE,Rect2(Vector2.ZERO,size),Rect2((full-crop)*.5,crop))
	var band := Rect2(0,size.y-180,size.x,180)
	draw_rect(band,Color("#04100eed"))
	draw_line(band.position,Vector2(size.x,band.position.y),Color("#ad9258"))
	Jade.frame(self)
