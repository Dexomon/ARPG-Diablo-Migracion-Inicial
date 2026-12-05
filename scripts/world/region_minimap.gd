extends Control
const Bridge = preload("res://scripts/integration/region_scene_bridge.gd")
var _layout: Dictionary = {}
var _player := Vector2i(-1,-1)
var _level := 1
var _explored: Dictionary = {}
const Detail = preload("res://scripts/world_detail/detail.gd")
var _roads: Dictionary = {}
var _sites: Array = []
var _found: Dictionary = {}
var _texture: ImageTexture
var _floors := 0
var _known_floors := 0
var overview := false

func configure(layout: Dictionary, explored: Dictionary = {}) -> void:
	_sites.clear()
	_found.clear()
	_layout = layout.duplicate(true)
	_roads = Detail.road_plan(_layout)
	_floors = 0
	for row in _layout.tiles:
		_floors += row.count(0)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	update_exploration(explored)

func update_exploration(explored: Dictionary) -> void:
	if _layout.is_empty(): return
	_explored = explored.duplicate()
	var image := Image.create_empty(_layout.width,_layout.height,false,Image.FORMAT_RGBA8)
	image.fill(Color("#10151b"))
	_known_floors = 0
	for cell in _explored:
		if _layout.tiles[cell.y][cell.x] == 0:
			_known_floors += 1
			image.set_pixelv(cell,Color("#b2a083") if _roads.has(cell) else Color("#7a857b"))
		else: image.set_pixelv(cell,Color("#424a48"))
	_texture = ImageTexture.create_from_image(image)
	queue_redraw()

func set_sites(placements: Array, found: Dictionary) -> void:
	if _sites != placements:
		_sites = placements.duplicate(true)
		_roads = Detail.road_plan(_layout,_sites)
		update_exploration(_explored)
	_found = found.duplicate()
	queue_redraw()

func percent() -> int:
	return roundi(100.0*_known_floors/maxi(1,_floors))

func update_marker(cell: Vector2i, level: int) -> void:
	if _player == cell and _level == level: return
	_player = cell
	_level = level
	queue_redraw()

func _draw() -> void:
	if _layout.is_empty() or _texture == null: return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#151c23"))
	var source_size := Vector2(_layout.width,_layout.height)
	if not overview: source_size = source_size.min(Vector2(21,21))
	var source_origin := (Vector2(_player)-source_size*.5).clamp(Vector2.ZERO,Vector2(_layout.width,_layout.height)-source_size)
	if overview: source_origin = Vector2.ZERO
	var scale := minf((size.x-12)/source_size.x,(size.y-36)/source_size.y)
	if scale <= 0: return
	var origin := (size-source_size*scale)*.5+Vector2(0,7)
	draw_texture_rect_region(_texture,Rect2(origin,source_size*scale),Rect2(source_origin,source_size))
	for gate in _layout.gates:
		var cell := Vector2i(gate.x,gate.y)
		if not _explored.has(cell) or not Rect2(source_origin,source_size).has_point(Vector2(cell)): continue
		var point := origin+(Vector2(cell)-source_origin+Vector2(.5,.5))*scale
		draw_circle(point,clampf(scale*.6,3,7),Color("#73c8a1") if Bridge.eligible(gate.toZone,_level) else Color("#da8a78"))
	for site in _sites:
		var c := Vector2i(site.x,site.y)
		if not _found.has(site.siteId) or not _explored.has(c) or not Rect2(source_origin,source_size).has_point(Vector2(c)): continue
		var point := origin+(Vector2(c)-source_origin+Vector2(.5,.5))*scale
		draw_circle(point,clampf(scale*.45,2.5,5),Color("#c8b38a"))
	if _player.x >= 0: draw_circle(origin+(Vector2(_player)-source_origin+Vector2(.5,.5))*scale,4.5,Color("#f4d07d"))
	var name_text: String = Bridge.World.get_zone(_layout.zoneId).name if overview else "TAB · Mapa local"
	draw_string(ThemeDB.fallback_font,Vector2(8,16),name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#e4e4df"))
	draw_string(ThemeDB.fallback_font,Vector2(8,size.y-6),"%d%% explorado" % percent(),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#c9aa75"))
