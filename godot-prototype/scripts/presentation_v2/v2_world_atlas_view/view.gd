extends Control
var _atlas:Dictionary={}
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func set_atlas(data:Dictionary)->void:
	_atlas=data.duplicate(true)
	queue_redraw()
func _draw()->void:
	if _atlas.is_empty() or size.x<320 or size.y<240:return
	var positions:Dictionary={}
	var font:=ThemeDB.fallback_font
	var row_h:float=(size.y-24.0)/5.0
	var col_w:float=(size.x-72.0)/8.0
	for n in _atlas.nodes:
		positions[n.key]=Vector2(68.0+(float(n.slot)+0.5)*col_w,12.0+(float(n.act)+0.5)*row_h)
	for e in _atlas.edges:
		if positions.has(e.from) and positions.has(e.to):draw_line(positions[e.from],positions[e.to],Color("#536477"),1.5,true)
	var route:Array=_atlas.route
	for i in range(1,route.size()):
		if positions.has(route[i-1]) and positions.has(route[i]):draw_line(positions[route[i-1]],positions[route[i]],Color("#e7bf6a"),3.0,true)
	for i in range(5):draw_string(font,Vector2(8,12+(i+0.5)*row_h),"Acto "+str(i+1),HORIZONTAL_ALIGNMENT_LEFT,60,13,Color("#e4cfac"))
	for n in _atlas.nodes:
		var p:Vector2=positions[n.key]
		var tint:=Color("#75c7a5") if n.allowed else (Color("#c07a72") if n.known else Color("#59606a"))
		if n.kind=="hub":draw_rect(Rect2(p-Vector2(7,7),Vector2(14,14)),tint)
		else:draw_circle(p,6,tint)
		var title:String=str(n.title)
		var width:float=col_w-3.0
		# Draw with fixed width; no buttons, no navigation callback.
		draw_string(font,p+Vector2(-width*0.5,20),title,HORIZONTAL_ALIGNMENT_CENTER,width,11,Color("#e1e0db"))
