extends Control
var _frame:Dictionary={}
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
func set_frame(frame:Dictionary)->void:
	_frame=frame.duplicate(true)
	queue_redraw()
func _draw()->void:
	if _frame.is_empty():return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#121922"))
	var scale:float=_frame.scale
	for cell in _frame.cells:
		draw_rect(Rect2(cell.point,Vector2.ONE*scale),Color("#505b66") if cell.wall else Color("#b5ab91"))
	for m in _frame.markers:
		var color:=Color("#77b9ec") if m.kind=="waypoint" else Color("#d5b77a")
		if m.kind=="gate":color=Color("#75c7a5") if m.status=="access_confirmed" else Color("#c07a72")
		var radius:=clampf(scale*0.65,2.0,5.0)
		if m.kind=="waypoint":draw_rect(Rect2(m.point-Vector2.ONE*radius,Vector2.ONE*radius*2),color)
		else:draw_circle(m.point,radius,color)
	if _frame.has_current:
		draw_circle(_frame.current,4.0,Color("#f4d07d"))
		draw_arc(_frame.current,6.0,0.0,TAU,20,Color("#101820"),1.5)
