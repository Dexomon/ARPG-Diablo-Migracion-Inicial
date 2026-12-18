extends Control
const Pins = preload("res://scripts/roadside_c/pins.gd")
var travelers: Callable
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
const Navigation=preload("res://scripts/waypoint_core/navigation.gd")
var navigation=Navigation.new()
var _waypoint:=Vector2i(-1,-1)
var _waypoint_unlocked:=false
var _guide:=false
var _tile_size:=9.0
var _route:Array[Vector2i]=[]

func set_waypoint(cell:Vector2i,unlocked:bool,tile_size:float,guide:bool=true)->void:
	_waypoint=cell
	_waypoint_unlocked=unlocked
	_tile_size=tile_size
	_guide=guide
	if navigation.target!=cell:navigation.configure(_layout,cell)
	_route.clear()
	if _guide:_route=navigation.path(_player)
	queue_redraw()

func waypoint_caption()->String:
	if _waypoint.x<0:return ""
	var distance:=navigation.distance_m(_player,_tile_size)
	var name_text:="Tránsito activo" if _waypoint_unlocked else "Piedra sin activar"
	return name_text+(" · %d m"%distance if distance>=0 else "")

func _map_point(c:Vector2i,source_origin:Vector2,origin:Vector2,scale:float)->Vector2:
	return origin+(Vector2(c)-source_origin+Vector2(.5,.5))*scale

func _diamond(point:Vector2,color:Color,extent:float)->void:
	var corners:=PackedVector2Array([point+Vector2(0,-extent),point+Vector2(extent,0),point+Vector2(0,extent),point+Vector2(-extent,0)])
	draw_colored_polygon(corners,Color("#06120f"))
	draw_polyline(PackedVector2Array([corners[0],corners[1],corners[2],corners[3],corners[0]]),color,2.,true)
	draw_circle(point,extent*.32,color)


func configure(layout: Dictionary, explored: Dictionary = {}) -> void:
	_sites.clear()
	_found.clear()
	_waypoint=Vector2i(-1,-1)
	navigation=Navigation.new()
	_route.clear()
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
	image.fill(Color("#071510"))
	_known_floors = 0
	for cell in _explored:
		if _layout.tiles[cell.y][cell.x] == 0:
			_known_floors += 1
			image.set_pixelv(cell,Color("#d3af70") if _roads.has(cell) else Color("#507c6b"))
		else: image.set_pixelv(cell,Color("#2c483e"))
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
	_route.clear()
	if _guide:_route=navigation.path(_player)
	queue_redraw()

func _draw() -> void:
	if _layout.is_empty() or _texture == null: return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#0a1c17"))
	var source_size := Vector2(_layout.width,_layout.height)
	if not overview: source_size = source_size.min(Vector2(21,21))
	var source_origin := (Vector2(_player)-source_size*.5).clamp(Vector2.ZERO,Vector2(_layout.width,_layout.height)-source_size)
	if overview: source_origin = Vector2.ZERO
	var scale := minf((size.x-12)/source_size.x,(size.y-52)/source_size.y)
	if scale <= 0: return
	var origin := (size-source_size*scale)*.5+Vector2(0,7)
	draw_texture_rect_region(_texture,Rect2(origin,source_size*scale),Rect2(source_origin,source_size))
	var bounds:=Rect2(source_origin,source_size)
	var waypoint_color:=Color("#60d7e9") if _waypoint_unlocked else Color("#eab75c")
	if _guide:
		for i in range(1,_route.size()):
			if not bounds.has_point(Vector2(_route[i-1])) or not bounds.has_point(Vector2(_route[i])):continue
			draw_line(_map_point(_route[i-1],source_origin,origin,scale),_map_point(_route[i],source_origin,origin,scale),Color("#72d5e3a0"),clampf(scale*.16,1.5,3.),true)
	for gate in _layout.gates:
		var cell := Vector2i(gate.x,gate.y)
		if not _explored.has(cell) or not Rect2(source_origin,source_size).has_point(Vector2(cell)): continue
		var point := origin+(Vector2(cell)-source_origin+Vector2(.5,.5))*scale
		draw_circle(point,clampf(scale*.6,3,7),Color("#86f5b2") if Bridge.eligible(gate.toZone,_level) else Color("#ff9986"))
	for site in _sites:
		var c := Vector2i(site.x,site.y)
		if not _found.has(site.siteId) or not _explored.has(c) or not Rect2(source_origin,source_size).has_point(Vector2(c)): continue
		var point := origin+(Vector2(c)-source_origin+Vector2(.5,.5))*scale
		draw_circle(point,clampf(scale*.45,2.5,5),Color("#ffdf9a"))
	Pins.draw(self,travelers,_explored,bounds,origin,scale)
	if _waypoint.x>=0:
		if bounds.has_point(Vector2(_waypoint)):
			_diamond(_map_point(_waypoint,source_origin,origin,scale),waypoint_color,6.5 if not overview else 8.)
		elif not overview and _guide and _route.size()>1:
			# Arrow points toward the first path cell outside the mini-map.
			var edge:=_route[1]
			for c in _route:
				if not bounds.has_point(Vector2(c)):break
				edge=c
			_diamond(_map_point(edge,source_origin,origin,scale).clamp(origin+Vector2(7,7),origin+source_size*scale-Vector2(7,7)),waypoint_color,6.)
	if _player.x >= 0: draw_circle(origin+(Vector2(_player)-source_origin+Vector2(.5,.5))*scale,4.5,Color("#ffdb84"))
	var name_text: String = Bridge.World.display_name(_layout.zoneId) if overview else "TAB · Mapa local"
	draw_string(ThemeDB.fallback_font,Vector2(8,16),name_text,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#fffdf5"))
	draw_string(ThemeDB.fallback_font,Vector2(8,size.y-18),"%d%% explorado" % percent(),HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#ffda87"))
	if _waypoint.x>=0:
		var distance:=navigation.distance_m(_player,_tile_size)
		var caption:=waypoint_caption() if overview else (("Activa" if _waypoint_unlocked else "Piedra")+(" · %dm"%distance if distance>=0 else ""))
		draw_string(ThemeDB.fallback_font,Vector2(8,size.y-4),caption,HORIZONTAL_ALIGNMENT_LEFT,size.x-12,11,waypoint_color)
