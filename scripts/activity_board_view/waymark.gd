extends Control
## Three route seals drawn in board coordinates; no asset import or font required.
var activity_type: String
func _draw()->void:
	var gold:=Color("#deb876")
	var blue:=Color("#8ac3c6")
	draw_polyline(PackedVector2Array([Vector2(16,1),Vector2(29,9),Vector2(29,23),Vector2(16,31),Vector2(3,23),Vector2(3,9),Vector2(16,1)]),gold,1.5,true)
	match activity_type:
		"contract":
			draw_polyline(PackedVector2Array([Vector2(9,20),Vector2(13,12),Vector2(18,18),Vector2(23,9)]),blue,2,true)
			draw_circle(Vector2(23,9),2,gold)
		"rift","extreme_rift":
			draw_polyline(PackedVector2Array([Vector2(19,5),Vector2(11,16),Vector2(19,15),Vector2(13,26)]),blue,2,true)
			if activity_type=="extreme_rift":draw_arc(Vector2(16,16),9,0.4,3.5,16,gold,2,true)
