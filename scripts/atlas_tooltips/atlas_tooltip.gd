extends PanelContainer
const Details = preload("res://scripts/atlas_tooltips/node_details.gd")
const Style = preload("res://scripts/ui/secondary_menu_style.gd")
var details := Details.new()
var heading := Label.new()
var body := Label.new()

func _ready() -> void:
	theme = Style.theme()
	var column := VBoxContainer.new()
	add_child(column)
	column.add_child(heading)
	heading.add_theme_color_override("font_color",Style.ACCENT)
	heading.add_theme_font_size_override("font_size",22)
	heading.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.size_flags_vertical = SIZE_EXPAND_FILL
	scroll.focus_mode = FOCUS_ALL
	column.add_child(scroll)
	scroll.add_child(body)
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.size_flags_horizontal = SIZE_EXPAND_FILL
	custom_minimum_size = Vector2(280,180)

func configure(authority) -> bool:
	return details.configure(authority)

func show_node(id: String) -> bool:
	var row := details.describe(id)
	if row.is_empty():
		heading.text = ""
		body.text = ""
		hide()
		return false
	heading.text = row.label
	body.text = "%s\n%s · Coste: %d\n%s\nRuta: %s\n\n%s" % [row.section,row.status,row.cost,row.requirement,row.route,row.effects]
	show()
	return true
