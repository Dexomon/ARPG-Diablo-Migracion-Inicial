extends Control
const View = preload("res://scripts/world/refuge_view.gd")
var _position := Vector3.ZERO
var _level := 1
var _objective := ""

func set_objective(id: String) -> void:
	var next := id if View.LOCATIONS.has(id) and id != "training" else ""
	if next == _objective: return
	_objective = next
	queue_redraw()
func update_marker(position: Vector3, level: int) -> void:
	if _position == position and _level == level: return
	_position = position
	_level = level
	queue_redraw()
func _point(p: Vector3) -> Vector2:
	return Vector2((p.x+View.EXTENT)/(2*View.EXTENT),(p.z+View.EXTENT)/(2*View.EXTENT))*size
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("#172329"))
	draw_rect(Rect2(Vector2(4,4),size-Vector2(8,8)),Color("#665b46"),false,1)
	draw_line(_point(Vector3(0,0,-23)),_point(Vector3(0,0,23)),Color("#756b53"),7)
	draw_line(_point(Vector3(-18,0,-15)),_point(Vector3(18,0,-15)),Color("#756b53"),5)
	draw_line(_point(Vector3(-18,0,4)),_point(Vector3(18,0,4)),Color("#756b53"),5)
	for id in View.LOCATIONS:
		if id == "training": continue
		var entry := View.Catalog.get_activity(id)
		var locked: bool = not entry.is_empty() and _level < entry.minLevel
		draw_circle(_point(View.LOCATIONS[id]),5,Color("#9b676b") if locked else Color("#83c4b0"))
		var names := {"crypt":"C","ruins":"R","caverns":"V","world":"W","training":"E","smith":"T","cube":"U","stash":"A","i0":"1","i1":"2","i2":"3","i3":"4"}
		draw_string(ThemeDB.fallback_font,_point(View.LOCATIONS[id])+Vector2(-3,-8),names[id],HORIZONTAL_ALIGNMENT_LEFT,-1,11,Color("#e4e4df"))
	if not _objective.is_empty():
		var objective_point := _point(View.LOCATIONS[_objective])
		draw_arc(objective_point,10.0,0.0,TAU,32,Color("#f5cf75"),2.0,true)
		draw_string(ThemeDB.fallback_font,Vector2(7,size.y-5),"Objetivo: "+View.NAMES[_objective],HORIZONTAL_ALIGNMENT_LEFT,size.x-14,11,Color("#f5cf75"))
	var transit:=_point(Vector3.ZERO)
	draw_polyline(PackedVector2Array([transit+Vector2(0,-7),transit+Vector2(7,0),transit+Vector2(0,7),transit+Vector2(-7,0),transit+Vector2(0,-7)]),Color("#60d7e9"),2.,true)
	draw_circle(transit,2,Color("#60d7e9"))
	draw_circle(_point(_position),4,Color("#f0cf80"))
	draw_string(ThemeDB.fallback_font,Vector2(7,15),"REFUGIO",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#e4e4df"))
