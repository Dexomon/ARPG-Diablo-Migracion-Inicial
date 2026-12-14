extends VBoxContainer
## Stateless display of the current selection between list and transaction.
const Jade = preload("res://scripts/ui/obsidian/skin.gd")
const Arsenal = preload("res://scripts/expeditions_c/arsenal.gd")
const WeaponPreview = preload("res://scripts/expeditions_c/weapon_preview.gd")
var _art := TextureRect.new()
var _weapon := WeaponPreview.new()
var _caption := Label.new()
var _stars := Label.new()

func _ready() -> void:
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_stretch_ratio = .81
	custom_minimum_size.x = 166
	_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_art.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_art.custom_minimum_size.y = 146
	_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_art)
	_weapon.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_weapon.add_theme_stylebox_override("normal",StyleBoxEmpty.new())
	add_child(_weapon)
	_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_caption.max_lines_visible = 2
	_caption.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	Jade.heading(_caption,22)
	add_child(_caption)
	_stars.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stars.add_theme_color_override("font_color",Jade.GOLD)
	_stars.add_theme_font_size_override("font_size",20)
	add_child(_stars)
	reset()

func reset() -> void:
	_caption.text = ""
	_caption.tooltip_text = ""
	_stars.hide()
	_art.texture = null
	_weapon.display({})

func display(title: String, art: Texture2D, piece: Dictionary = {}, count: int = -1) -> void:
	_caption.text = title
	_caption.tooltip_text = title
	_art.visible = not _weapon.display(Arsenal.describe(piece))
	_art.texture = art
	_stars.visible = count >= 0 and count <= 5
	if _stars.visible:
		_stars.text = "★ ".repeat(count) + "☆ ".repeat(5-count)
		_stars.tooltip_text = "%d de 5 estrellas" % count
