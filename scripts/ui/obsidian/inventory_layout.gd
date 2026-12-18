extends Control
## Coordinates belong to the 600×800 engraving. No storage or inventory logic.
const Style = preload("res://scripts/ui/obsidian/compact.gd")
const Jade = preload("res://scripts/ui/obsidian/skin.gd")
const Classes = preload("res://scripts/class_presentation/catalog.gd")
const FRAME = preload("res://assets/edran_obsidian_c/inventory_frame.svg")
const EMPTY_CELL = preload("res://assets/edran_obsidian_c/inventory_cell.svg")
const WIDTH := 600
const HEIGHT := 800
const SIDE := 400
const COLUMNS := 12
const PITCH := 47
const GAP := 2
# Diagonal blades from Edran's art atlas, shown upright on the long rack.
const LONG_ARMS := ["mandoble","daga","baculo","varita","maza"]
const BAG := [19,498,562,233]
const GEAR := [0,65,600,316]
# Absolute anchors, independent of equipment dictionary/iteration order.
const WELLS := {
	"arma":[29,88,107,212],
	"casco":[247,71,106,97],
	"pecho":[240,177,120,162],
	"guantes":[140,268,90,102],
	"botas":[370,268,94,102],
	"anillo":[163,181,65,73],
	"amuleto":[372,172,65,82]
}
var page := Control.new()
var inspector := PanelContainer.new()
var details := VBoxContainer.new()
var actions := VBoxContainer.new()
var body_scroll := ScrollContainer.new()
var dismiss := Button.new()
var _standard := TextureRect.new()
var _hero := Label.new()
var _rank := Label.new()
var _gold := Label.new()
var _coin := TextureRect.new()
var _last_class := ""
var _overlay := false
static var _rims := {}

static func place(parent: Control, node: Control, rect: Array) -> void:
	parent.add_child(node)
	node.position = Vector2(rect[0],rect[1])
	node.size = Vector2(rect[2],rect[3])

static func _text(label: Label, font_size: int, color: Color) -> void:
	label.add_theme_font_override("font",Jade.BOLD)
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_color",color)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.clip_text = true
	label.mouse_filter = MOUSE_FILTER_IGNORE

func build(owner_panel: PanelContainer) -> void:
	owner_panel.theme = Jade.theme(true)
	owner_panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	owner_panel.mouse_filter = MOUSE_FILTER_IGNORE
	var host := Control.new()
	host.mouse_filter = MOUSE_FILTER_IGNORE
	owner_panel.add_child(host)
	host.add_child(self)
	mouse_filter = MOUSE_FILTER_IGNORE
	page.mouse_filter = MOUSE_FILTER_STOP
	page.draw.connect(_draw_page)
	place(self,page,[SIDE,0,WIDTH,HEIGHT])
	_standard.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_standard.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_standard.mouse_filter = MOUSE_FILTER_IGNORE
	place(page,_standard,[491,118,54,54])
	_text(_hero,15,Jade.WHITE)
	_text(_rank,17,Jade.GOLD)
	_text(_gold,17,Jade.GOLD)
	place(page,_hero,[455,190,126,26])
	place(page,_rank,[459,217,118,24])
	_coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_coin.texture = preload("res://assets/edran_items/resource_gold.svg")
	_coin.mouse_filter = MOUSE_FILTER_IGNORE
	place(page,_coin,[19,749,34,34])
	place(page,_gold,[60,750,207,32])
	_gold.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	inspector.hide()
	Jade.mount(inspector,16,true)
	place(self,inspector,[0,58,386,684])
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation",7)
	inspector.add_child(column)
	var row := HBoxContainer.new()
	column.add_child(row)
	var heading := Style.label("Pieza seleccionada",19,Jade.GOLD)
	heading.size_flags_horizontal = SIZE_EXPAND_FILL
	row.add_child(heading)
	dismiss.text = "Volver"
	dismiss.custom_minimum_size.y = 38
	row.add_child(dismiss)
	column.add_child(HSeparator.new())
	# Only the information body scrolls. The title and action buttons stay
	# reachable even when a long localized title or attributes wrap.
	body_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	body_scroll.size_flags_vertical = SIZE_EXPAND_FILL
	body_scroll.follow_focus = true
	column.add_child(body_scroll)
	details.size_flags_horizontal = SIZE_EXPAND_FILL
	details.add_theme_constant_override("separation",7)
	body_scroll.add_child(details)
	actions.add_theme_constant_override("separation",5)
	column.add_child(actions)

func _draw_page() -> void:
	Jade.landscape(page)
	page.draw_texture_rect(FRAME,Rect2(Vector2.ZERO,page.size),false)

func fit(owner_panel: PanelContainer) -> void:
	var screen := get_viewport_rect().size
	var available := screen-Vector2(24,24)
	_overlay = available.x < available.y*1.10
	var width := WIDTH if _overlay else WIDTH+SIDE
	var factor := minf(1.25,minf(available.x/width,available.y/HEIGHT))
	factor = maxf(.01,factor)
	owner_panel.size = Vector2(width,HEIGHT)*factor
	owner_panel.position = (screen-owner_panel.size)*.5
	if not _overlay:
		owner_panel.position.x = screen.x-12-owner_panel.size.x
	size = Vector2(width,HEIGHT)
	scale = Vector2.ONE * factor
	page.position.x = 0 if _overlay else SIDE
	inspector.size = Vector2(386,684)
	inspector.position.x = (WIDTH-inspector.size.x)*.5 if _overlay else 0
	page.visible = not (_overlay and inspector.visible)

func inspect(enabled: bool) -> void:
	if enabled:
		inspector.size = Vector2(386,684)
		body_scroll.scroll_vertical = 0
	inspector.visible = enabled
	page.visible = not (_overlay and enabled)

func update_hero(cls: String, level: int, wallet: Variant) -> void:
	if cls!=_last_class:
		_last_class = cls
		_standard.texture = Classes.visual(cls).texture
		_hero.text = str(Classes.describe(cls).get("name",cls.capitalize()))
	_rank.text = "Nv. %d"%level
	_coin.visible = wallet is int
	_gold.visible = _coin.visible
	if _coin.visible:
		_gold.text = "%d"%wallet
		_gold.tooltip_text = "Oro disponible · "+_gold.text
		_gold.mouse_filter = MOUSE_FILTER_PASS

static func place_gear(parent: Control, tile: Button, slot: String, caption: String) -> void:
	var cell: Array = WELLS[slot]
	place(parent,tile,[cell[0]-GEAR[0],cell[1]-GEAR[1],cell[2],cell[3]])
	var legend := Label.new()
	_text(legend,15,Jade.SOFT if tile.disabled else Jade.WHITE)
	legend.text = caption
	place(tile,legend,[0,cell[3]-23,cell[2],21])

static func _rim(fill: Color, border: Color, gear: bool, thickness: int) -> StyleBoxFlat:
	# The rarity palette is finite. Share styles among all cells and refreshes.
	var key := "%s/%s/%d/%d"%[fill.to_html(),border.to_html(),int(gear),thickness]
	if _rims.has(key): return _rims[key]
	var rim := Jade.box(fill,border,3 if gear else 2,thickness)
	if gear: rim.content_margin_bottom = 23
	_rims[key] = rim
	return rim

static func _engrave(tile: Button, metal: Color) -> void:
	for x in [-1,1]:
		for y in [-1,1]:
			var corner := Vector2(3 if x>0 else tile.size.x-3,3 if y>0 else tile.size.y-3)
			tile.draw_polyline(PackedVector2Array([corner+Vector2(x*9,0),corner,corner+Vector2(0,y*9)]),metal,1.5,true)

static func hang_weapon(tile: Button, base: String) -> void:
	# Unique/set artwork (separate SVGs), bows and paired weapons retain
	# their original framing. Leave Button.icon as the verified texture.
	if base not in LONG_ARMS or not tile.icon is AtlasTexture: return
	for state in ["normal","hover","pressed","hover_pressed","focus"]:
		tile.add_theme_color_override("icon_"+state+"_color",Color.TRANSPARENT)
	tile.clip_contents = true
	var weapon := TextureRect.new()
	weapon.texture = tile.icon
	weapon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	weapon.mouse_filter = MOUSE_FILTER_IGNORE
	place(tile,weapon,[-19,21,145,145])
	weapon.pivot_offset = weapon.size*.5
	weapon.rotation = -.55

static func style_slot(tile: Button, gear: bool, tint: Color, chosen: bool) -> void:
	tile.expand_icon = true
	tile.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tile.clip_text = true
	var metal := Color("#a48a58") if gear else Color("#4f5037")
	var edge := Jade.GOLD if chosen else tint.darkened(.26)
	var fill := Jade.SELECTED if chosen else Color("#091b18").lerp(tint,.055)
	tile.add_theme_stylebox_override("disabled",_rim(Color("#051311ec"),metal,gear,1))
	tile.add_theme_stylebox_override("normal",_rim(fill,edge,gear,2 if chosen or gear else 1))
	for state in ["hover","pressed","hover_pressed"]:
		tile.add_theme_stylebox_override(state,_rim(Color("#244438"),Jade.GOLD,gear,2))
	tile.add_theme_stylebox_override("focus",_rim(Color.TRANSPARENT,Jade.JADE,gear,2))
	if gear:
		tile.draw.connect(_engrave.bind(tile,Jade.GOLD if chosen else metal.lightened(.22)))
		tile.add_theme_color_override("icon_disabled_color",Color("#82988668"))
	elif tile.disabled:
		tile.icon = EMPTY_CELL
		tile.add_theme_color_override("icon_disabled_color",Color.WHITE)
	if chosen: tile.draw.connect(Jade._corners.bind(tile))
