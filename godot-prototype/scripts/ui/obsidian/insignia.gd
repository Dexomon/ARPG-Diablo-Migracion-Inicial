extends RefCounted
## One original plate. Buttons retain their captions and keyboard focus.
const PLATE = preload("res://assets/edran_obsidian_c/insignia.svg")
const SIGNS := ["inventory","skills","sheet","atlas","paragon","progression","journal","world",
	"local","codex","activities","workshop","cube","options","save","back",
	"audio","display","air","travel","talk","help","thumb","resume"]
static var _tiles := {}

static func tile(key: String) -> AtlasTexture:
	if not _tiles.has(key):
		var i := SIGNS.find(key)
		if i < 0:
			return null
		var art := AtlasTexture.new()
		art.atlas = PLATE
		art.region = Rect2((i%8)*64,floori(i/8.0)*64,64,64)
		art.filter_clip = true
		_tiles[key] = art
	return _tiles[key]

static func mark(button: Button, key: String, pixels: int = 26) -> Button:
	button.icon = tile(key)
	button.expand_icon = true
	button.add_theme_constant_override("icon_max_width",pixels)
	button.add_theme_constant_override("h_separation",10)
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	return button

static func emblem(parent: Control, key: String, pixels: int) -> TextureRect:
	return illustration(parent,tile(key),pixels)

static func illustration(parent: Control, texture: Texture2D, pixels: int) -> TextureRect:
	var art := TextureRect.new()
	art.texture = texture
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size = Vector2.ONE * pixels
	parent.add_child(art)
	return art
