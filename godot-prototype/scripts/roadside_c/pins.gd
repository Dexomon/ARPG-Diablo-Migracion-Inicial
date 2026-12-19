extends RefCounted
## A discovered meeting place gets a speech bubble. The marked objective
## gets a mint cross. Neither symbol reveals new cells through the fog.
static func draw(map: Control, source: Callable, seen: Dictionary, bounds: Rect2,
		origin: Vector2, scale: float) -> void:
	if not source.is_valid(): return
	for pin in source.call():
		var cell: Vector2i = pin.cell
		if not seen.has(cell) or not bounds.has_point(Vector2(cell)): continue
		var center := origin+(Vector2(cell)-bounds.position+Vector2(.5,.5))*scale
		var tone := Color("#fff1b0") if pin.kind=="talk" else Color("#80ffdd")
		map.draw_circle(center,5.6,Color("#091914"))
		if pin.kind=="camp":
			map.draw_polyline(PackedVector2Array([center+Vector2(-4,3),center+Vector2(0,-4),
				center+Vector2(4,3),center+Vector2(-4,3)]),tone,1.6)
		elif pin.kind=="goal":
			map.draw_line(center+Vector2.UP*4,center+Vector2.DOWN*4,tone,2)
			map.draw_line(center+Vector2.LEFT*4,center+Vector2.RIGHT*4,tone,2)
		else:
			map.draw_circle(center+Vector2.UP,3.6,tone)
			map.draw_colored_polygon(PackedVector2Array([center+Vector2(-2,1),
				center+Vector2(-3,4),center+Vector2(2,1)]),tone)
