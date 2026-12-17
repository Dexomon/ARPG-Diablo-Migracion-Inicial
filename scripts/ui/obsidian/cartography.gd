extends RefCounted
## Background only. Every route, tile and label is drawn by the owning map.
const Jade = preload("res://scripts/ui/obsidian/skin.gd")
const TINT := [Color("#7bc5a2"),Color("#dda875"),Color("#8dbfd6"),Color("#daa47f"),Color("#b69ede")]

static func engrave(surface: Control, act: int) -> void:
	var size := surface.size
	var center := size * .5
	var radius := minf(size.x,size.y) * .44
	var tint: Color = TINT[act]
	surface.draw_rect(Rect2(Vector2.ZERO,size),Color("#061612be"))
	for band in range(14):
		var line := PackedVector2Array()
		for step in range(65):
			var a := step * TAU / 64.0
			var scale := .095 + band*.046
			var ridge := .048*sin(5*a+act+scale*2.6)+.017*cos(12*a-scale*4.7)+.009*sin(21*a)
			line.append(center + Vector2.from_angle(a)*size*(scale+ridge))
		surface.draw_polyline(line,Color(tint,.16 if band%3==0 else .076),1.0,true)
	for ratio in [.93,1.0]:
		surface.draw_arc(center,radius*ratio,0,TAU,80,Color(Jade.GOLD,.36),1.0,true)
	for i in range(48):
		var axis := Vector2.from_angle(TAU*i/48.0)
		surface.draw_line(center+axis*radius,center+axis*(radius-(10 if i%6==0 else 3)),Color(Jade.GOLD,.46),1,true)
