extends Control
const Pins = preload("res://scripts/roadside_c/pins.gd")
var travelers: Callable
## Session-only map renderer. V2 geometry comes from the physical projection;
## never generate terrain or expose positions of undiscovered objects.
const RADIUS:=4
const Jade = preload("res://scripts/ui/obsidian/skin.gd")
const PASSAGE := Color("#92f5bc")
const CLOSED := Color("#ff9b84")
const STONE := Color("#74d5ff")
const SITE := Color("#fce5b1")
const DIRECTIONS:=[Vector2i(1,0),Vector2i(-1,0),Vector2i(0,1),Vector2i(0,-1)]
var _layout:Dictionary={}
var _seen:Dictionary={}
var _allowed:Array=[]
var _waypoint:Dictionary={}
var _sites:Array=[]
var _image:Image
var _texture:ImageTexture
var _cell:=Vector2i(-1,-1)
var _floor_total:=0
var _floor_seen:=0
var _title:=""
var _overview:=false
var _updates:=0

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	get_viewport().size_changed.connect(_resize)
	_resize()

func _resize()->void:
	offset_right=-16
	offset_top=16
	var room := get_viewport_rect().size
	offset_left = -16.0 - (minf(512.0,room.x-32.0) if _overview else 220.0)
	offset_bottom = 16.0 + (minf(478.0,room.y-48.0) if _overview else 236.0)
	queue_redraw()

func toggle_overview()->void:
	_overview=not _overview
	_resize()

func configure(projection:Dictionary,explored:Dictionary,allowed:Array,title:String)->bool:
	var layout:Variant=projection.get("layout")
	if not layout is Dictionary or not layout.get("width") is int or not layout.get("height") is int or layout.width<1 or layout.height<1 or layout.width>512 or layout.height>512 or not layout.get("tiles") is Array or layout.tiles.size()!=layout.height:return false
	var total:=0
	for row in layout.tiles:
		if not row is Array or row.size()!=layout.width:return false
		for tile in row:
			if tile!=0 and tile!=1:return false
			if tile==0:total+=1
	if total<=0:return false
	for c in explored:
		if not c is Vector2i or c.x<0 or c.y<0 or c.x>=layout.width or c.y>=layout.height:return false
	_layout=layout.duplicate(true)
	_allowed=allowed.duplicate()
	_title=title
	_waypoint=projection.get("waypoint",{}).duplicate(true)
	_sites=projection.get("sitePlacements",[]).duplicate(true)
	_seen={}
	_floor_total=total
	_floor_seen=0
	_cell=Vector2i(-1,-1)
	_image=Image.create_empty(layout.width,layout.height,false,Image.FORMAT_RGBA8)
	_image.fill(Color("#081510"))
	for c in explored:_reveal(c)
	_texture=ImageTexture.create_from_image(_image)
	_updates+=1
	queue_redraw()
	return true

func _inside(c:Vector2i)->bool:
	return not _layout.is_empty() and c.x>=0 and c.y>=0 and c.x<_layout.width and c.y<_layout.height

func _reveal(c:Vector2i)->bool:
	if not _inside(c) or _seen.has(c):return false
	_seen[c]=true
	var floor_cell:bool=_layout.tiles[c.y][c.x]==0
	if floor_cell:_floor_seen+=1
	_image.set_pixelv(c,Color("#567e6d") if floor_cell else Color("#263f36"))
	return true

func update_marker(c:Vector2i)->bool:
	if c==_cell or not _inside(c) or _layout.tiles[c.y][c.x]!=0:return false
	_cell=c
	var queue:Array[Vector2i]=[c]
	var depths:Dictionary={c:0}
	var dirty:=false
	var i:=0
	while i<queue.size():
		var point:=queue[i]
		i+=1
		if _reveal(point):dirty=true
		if depths[point]>=RADIUS or _layout.tiles[point.y][point.x]!=0:continue
		for d in DIRECTIONS:
			var neighbor:Vector2i=point+d
			if not _inside(neighbor) or depths.has(neighbor):continue
			depths[neighbor]=depths[point]+1
			queue.append(neighbor)
	if dirty:
		_texture.update(_image)
		_updates+=1
	queue_redraw()
	return true

func explored()->Dictionary:return _seen.duplicate()
func is_revealed(cell:Vector2i)->bool:return _seen.has(cell)
func percent()->int:return roundi(100.0*_floor_seen/maxi(1,_floor_total))
func inspection()->Dictionary:return {"seen":_seen.size(),"knownFloors":_floor_seen,"totalFloors":_floor_total,"percent":percent(),"updates":_updates,"cell":_cell,"overview":_overview}

func _point(c:Vector2i,source:Vector2,origin:Vector2,scale:float)->Vector2:
	return origin+(Vector2(c)-source+Vector2(.5,.5))*scale

func _mark(point: Vector2, kind: int, radius: float) -> void:
	draw_circle(point,radius+1.6,Jade.INK)
	match kind:
		0:
			draw_circle(point,radius,Jade.GOLD)
			draw_arc(point,radius+3,0,TAU,24,Jade.WHITE,1.3,true)
		1:
			draw_circle(point,radius,PASSAGE)
		2:
			draw_line(point-Vector2.ONE*radius,point+Vector2.ONE*radius,CLOSED,2,true)
			var diagonal := Vector2(1,-1)*radius
			draw_line(point-diagonal,point+diagonal,CLOSED,2,true)
		3:
			draw_rect(Rect2(point-Vector2.ONE*radius,Vector2.ONE*2*radius),SITE)
		4:
			draw_colored_polygon(PackedVector2Array([point+Vector2.UP*radius,point+Vector2.RIGHT*radius,
				point+Vector2.DOWN*radius,point+Vector2.LEFT*radius]),STONE)

func _draw()->void:
	if _layout.is_empty() or _texture==null:return
	if _overview:
		Jade.landscape(self)
	else:
		draw_rect(Rect2(Vector2.ZERO,size),Jade.TILE)
		draw_rect(Rect2(Vector2(.5,.5),size-Vector2.ONE),Jade.LINE,false,1.0)
	var header := 62.0 if _overview else 26.0
	var footer := 46.0 if _overview else 22.0
	var extent:=Vector2(_layout.width,_layout.height)
	var source_size:=extent if _overview else extent.min(Vector2(23,23))
	var source:=Vector2.ZERO if _overview else (Vector2(_cell)-source_size*.5).clamp(Vector2.ZERO,extent-source_size)
	var scale:=minf((size.x-16)/source_size.x,(size.y-header-footer)/source_size.y)
	if scale<=0:return
	var origin:=Vector2((size.x-source_size.x*scale)*.5,header+(size.y-header-footer-source_size.y*scale)*.5)
	var bounds:=Rect2(source,source_size)
	draw_texture_rect_region(_texture,Rect2(origin,source_size*scale),bounds)
	for gate in _layout.gates:
		var c:=Vector2i(gate.x,gate.y)
		if _seen.has(c) and bounds.has_point(Vector2(c)):
			_mark(_point(c,source,origin,scale),1 if gate.toZone in _allowed else 2,clampf(scale*.55,3,5))
	for site in _sites:
		var c:=Vector2i(site.x,site.y)
		if _seen.has(c) and bounds.has_point(Vector2(c)):
			_mark(_point(c,source,origin,scale),3,3.2)
	if not _waypoint.is_empty():
		var c:=Vector2i(_waypoint.x,_waypoint.y)
		if _seen.has(c) and bounds.has_point(Vector2(c)):
			_mark(_point(c,source,origin,scale),4,5)
	Pins.draw(self,travelers,_seen,bounds,origin,scale)
	if bounds.has_point(Vector2(_cell)):
		_mark(_point(_cell,source,origin,scale),0,4.5)
	if _overview:
		draw_texture_rect(Jade.Signs.tile("local"),Rect2(12,5,31,31),false)
		draw_string(Jade.DISPLAY,Vector2(51,30),_title,HORIZONTAL_ALIGNMENT_LEFT,size.x-64,24,Jade.WHITE)
		draw_rect(Rect2(16,54,size.x-32,3),Jade.LINE)
		draw_rect(Rect2(16,54,(size.x-32)*percent()*.01,3),Jade.JADE)
		draw_string(Jade.BOLD,Vector2(16,49),"%d%% explorado   ·   Tab para reducir"%percent(),HORIZONTAL_ALIGNMENT_LEFT,size.x-32,14,Jade.GOLD)
		var names := ["Vos","Paso","Cerrado","Sitio","Piedra"]
		var spacing := (size.x-16.0)/names.size()
		for i in names.size():
			var center := Vector2(18+spacing*i,size.y-22)
			_mark(center,i,4.0)
			draw_string(ThemeDB.fallback_font,center+Vector2(12,5),names[i],HORIZONTAL_ALIGNMENT_LEFT,spacing-21,13,Jade.WHITE)
	else:
		draw_string(Jade.BOLD,Vector2(8,18),_title,HORIZONTAL_ALIGNMENT_LEFT,size.x-16,14,Jade.WHITE)
		draw_string(ThemeDB.fallback_font,Vector2(8,size.y-6),"%d%% explorado · Tab para ampliar"%percent(),HORIZONTAL_ALIGNMENT_LEFT,size.x-16,12,Jade.GOLD)
