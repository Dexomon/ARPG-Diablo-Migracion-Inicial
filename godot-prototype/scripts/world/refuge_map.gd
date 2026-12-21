extends Control
const TradeSign = preload("res://scripts/ui/obsidian/trade_sign.gd")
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
	return Vector2.ONE*7 + Vector2((p.x+View.EXTENT)/(2*View.EXTENT),(p.z+View.EXTENT)/(2*View.EXTENT))*(size-Vector2.ONE*14)
func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO,size),Color("#081814"))
	draw_rect(Rect2(Vector2(4,4),size-Vector2(8,8)),Color("#987845"),false,1)
	var unit := (size.x-14)/(2*View.EXTENT)
	for lane in View.Plan.TOWN.roads:
		draw_line(_point(Vector3(lane[0],0,lane[1])),_point(Vector3(lane[2],0,lane[3])),Color("#796246"),unit*lane[4],true)
	for home in View.Plan.TOWN.buildings:
		var corner := _point(Vector3(home[1]-home[3]*.5,0,home[2]-home[4]))
		var box := Rect2(corner,Vector2(home[3],home[4])*unit)
		draw_rect(box,Color("#977354") if home[0] in View.Plan.ROOMS else Color("#425850"))
		draw_rect(box,Color("#c49d6e"),false,1)
		if home[0] in TradeSign.MOTIFS:
			var badge := TradeSign.Art.tile(TradeSign.MOTIFS[home[0]])
			draw_rect(box.grow(-1),Color("#102120"))
			draw_texture_rect(badge,Rect2(box.get_center()-Vector2.ONE*7,Vector2(14,14)),false)
	for id in View.LOCATIONS:
		if id == "training": continue
		var entry := View.Catalog.get_activity(id)
		var locked: bool = not entry.is_empty() and _level < entry.minLevel
		draw_circle(_point(View.LOCATIONS[id]),5,Color("#e29080") if locked else Color("#9ae6c1"))
		var names := {"crypt":"C","ruins":"R","caverns":"V","world":"Mundo","training":"E","smith":"T","cube":"U","stash":"A","i0":"1","i1":"2","i2":"3","i3":"4"}
		var shift := Vector2(-3,17) if id=="ruins" else Vector2(-3,-8)
		if id=="world": shift = Vector2(-19,-8)
		if id in TradeSign.MOTIFS: shift = Vector2(-3,4)
		var ink := Color("#0b211e") if id in TradeSign.MOTIFS else Color("#fffdf5")
		draw_string(ThemeDB.fallback_font,_point(View.LOCATIONS[id])+shift,names[id],HORIZONTAL_ALIGNMENT_LEFT,-1,11,ink)
	if not _objective.is_empty():
		var objective_point := _point(View.LOCATIONS[_objective])
		draw_arc(objective_point,10.0,0.0,TAU,32,Color("#f5cf75"),2.0,true)
		draw_string(ThemeDB.fallback_font,Vector2(7,size.y-5),"Objetivo: "+View.NAMES[_objective],HORIZONTAL_ALIGNMENT_LEFT,size.x-14,11,Color("#f5cf75"))
	var transit:=_point(Vector3.ZERO)
	draw_polyline(PackedVector2Array([transit+Vector2(0,-7),transit+Vector2(7,0),transit+Vector2(0,7),transit+Vector2(-7,0),transit+Vector2(0,-7)]),Color("#60d7e9"),2.,true)
	draw_circle(transit,2,Color("#60d7e9"))
	draw_circle(_point(_position),4,Color("#f0cf80"))
	draw_string(ThemeDB.fallback_font,Vector2(7,15),"REFUGIO",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#fffdf5"))
