extends Control
var _layout: Dictionary = {}
var _player := Vector2i(-1,-1)
var _exit_unlocked := false

func configure(layout: Dictionary) -> void:
	_layout = layout.duplicate(true)
	queue_redraw()

func update_marker(cell: Vector2i, unlocked: bool) -> void:
	if cell == _player and unlocked == _exit_unlocked: return
	_player = cell
	_exit_unlocked = unlocked
	queue_redraw()

func _draw() -> void:
	if _layout.is_empty(): return
	draw_rect(Rect2(Vector2.ZERO,size),Color("#151c23"))
	var scale := minf((size.x-12)/_layout.width,(size.y-12)/_layout.height)
	var origin := (size - Vector2(_layout.width,_layout.height)*scale)*.5
	for y in range(_layout.height):
		for x in range(_layout.width):
			if _layout.tiles[y][x] == 0:
				draw_rect(Rect2(origin+Vector2(x,y)*scale,Vector2.ONE*scale),Color("#7b7d76"))
	var exit := Vector2(_layout.exit.x,_layout.exit.y)
	draw_rect(Rect2(origin+exit*scale,Vector2.ONE*scale),Color("#60cc86") if _exit_unlocked else Color("#db8469"))
	if _player.x >= 0:
		draw_circle(origin+(Vector2(_player)+Vector2(.5,.5))*scale,maxf(2.5,scale*.55),Color("#73c7ed"))
