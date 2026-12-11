extends Control
## Session-only map renderer. V2 geometry comes from the physical projection;
## never generate terrain or expose positions of undiscovered objects.
const RADIUS:=4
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
	_resize()

func _resize()->void:
	offset_right=-16
	offset_top=16
	offset_left=-416 if _overview else -236
	offset_bottom=396 if _overview else 252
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
	_image.fill(Color("#0e141c"))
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
	_image.set_pixelv(c,Color("#9b9982") if floor_cell else Color("#414c51"))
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
func percent()->int:return roundi(100.0*_floor_seen/maxi(1,_floor_total))
func inspection()->Dictionary:return {"seen":_seen.size(),"knownFloors":_floor_seen,"totalFloors":_floor_total,"percent":percent(),"updates":_updates,"cell":_cell,"overview":_overview}

func _point(c:Vector2i,source:Vector2,origin:Vector2,scale:float)->Vector2:
	return origin+(Vector2(c)-source+Vector2(.5,.5))*scale

func _draw()->void:
	if _layout.is_empty() or _texture==null:return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#131b23"))
	draw_rect(Rect2(Vector2(.5,.5),size-Vector2.ONE),Color("#887351"),false,1.0)
	var extent:=Vector2(_layout.width,_layout.height)
	var source_size:=extent if _overview else extent.min(Vector2(23,23))
	var source:=Vector2.ZERO if _overview else (Vector2(_cell)-source_size*.5).clamp(Vector2.ZERO,extent-source_size)
	var scale:=minf((size.x-16)/source_size.x,(size.y-48)/source_size.y)
	if scale<=0:return
	var origin:=Vector2((size.x-source_size.x*scale)*.5,26+(size.y-48-source_size.y*scale)*.5)
	var bounds:=Rect2(source,source_size)
	draw_texture_rect_region(_texture,Rect2(origin,source_size*scale),bounds)
	for gate in _layout.gates:
		var c:=Vector2i(gate.x,gate.y)
		if _seen.has(c) and bounds.has_point(Vector2(c)):
			var color:=Color("#75c7a5") if gate.toZone in _allowed else Color("#c07a72")
			draw_circle(_point(c,source,origin,scale),clampf(scale*.55,3,6),color)
	for site in _sites:
		var c:=Vector2i(site.x,site.y)
		if _seen.has(c) and bounds.has_point(Vector2(c)):draw_circle(_point(c,source,origin,scale),3.5,Color("#d5b77a"))
	if not _waypoint.is_empty():
		var c:=Vector2i(_waypoint.x,_waypoint.y)
		if _seen.has(c) and bounds.has_point(Vector2(c)):
			var p:=_point(c,source,origin,scale)
			draw_rect(Rect2(p-Vector2(3,3),Vector2(6,6)),Color("#77b9ec"))
	if bounds.has_point(Vector2(_cell)):
		draw_circle(_point(_cell,source,origin,scale),4.5,Color("#f4d07d"))
	draw_string(ThemeDB.fallback_font,Vector2(8,18),_title,HORIZONTAL_ALIGNMENT_LEFT,size.x-16,13,Color("#e4e4df"))
	draw_string(ThemeDB.fallback_font,Vector2(8,size.y-7),"%d%% explorado · TAB: mapa"%percent(),HORIZONTAL_ALIGNMENT_LEFT,size.x-16,11,Color("#c9aa75"))
