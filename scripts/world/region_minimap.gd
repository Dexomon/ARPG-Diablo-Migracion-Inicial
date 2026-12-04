extends Control
const Bridge = preload("res://scripts/integration/region_scene_bridge.gd")
var _layout: Dictionary = {}
var _player := Vector2i(-1,-1)
var _level := 1

func configure(layout: Dictionary) -> void:
	_layout = layout.duplicate(true)
	queue_redraw()

func update_marker(cell: Vector2i, level: int) -> void:
	if _player == cell and _level == level: return
	_player = cell
	_level = level
	queue_redraw()

func _draw() -> void:
	if _layout.is_empty(): return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#151c23"))
	var scale := minf((size.x-12)/_layout.width,(size.y-30)/_layout.height)
	var origin := (size-Vector2(_layout.width,_layout.height)*scale)*.5 + Vector2(0,8)
	for y in range(_layout.height):
		for x in range(_layout.width):
			if _layout.tiles[y][x] == 0:
				draw_rect(Rect2(origin+Vector2(x,y)*scale,Vector2.ONE*scale),Color("#7a857b"))
	for gate in _layout.gates:
		var point := origin+(Vector2(gate.x,gate.y)+Vector2(.5,.5))*scale
		draw_circle(point,maxf(3,scale*.7),Color("#73c8a1") if Bridge.eligible(gate.toZone,_level) else Color("#da8a78"))
	if _player.x >= 0: draw_circle(origin+(Vector2(_player)+Vector2(.5,.5))*scale,3.5,Color("#f4d07d"))
	draw_string(ThemeDB.fallback_font,Vector2(8,16),"ACTO %d · %s" % [Bridge.Catalog.get_region(_layout.zoneId).actIndex+1,_layout.zoneId.to_upper()],HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#e4e4df"))
