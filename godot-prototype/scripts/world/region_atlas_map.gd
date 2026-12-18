extends Control
const Chart = preload("res://scripts/ui/obsidian/cartography.gd")
const Jade = preload("res://scripts/ui/obsidian/skin.gd")
## A's read-only diagram; edges from WorldCatalog, never an alternate graph.
const World = preload("res://scripts/world_core/world_catalog.gd")
const POS := {"town":Vector2(.5,.86),"f":Vector2(.5,.49),"c":Vector2(.23,.28),"m":Vector2(.12,.08),"h":Vector2(.77,.28),"s":Vector2(.88,.08),"l":Vector2(.34,.08),"r":Vector2(.66,.08)}
var _act := 0
var _current := "town"
var _seen: Array = []

func configure(act: int, current: String, discovered: Array) -> void:
	_act = clampi(act,0,4)
	_current = current
	_seen = discovered.duplicate()
	queue_redraw()

func _ready() -> void:
	clip_contents = true
	custom_minimum_size = Vector2(360,235)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _position(key: String) -> Vector2:
	return Vector2(16,12)+POS[key]*(size-Vector2(32,30))

func _draw() -> void:
	Chart.engrave(self,_act)
	for key in POS:
		var source: String = "town" if key == "town" else key+str(_act)
		for other in World.list_neighbors(source):
			var neighbor: String = "town" if other == "town" else other.substr(0,1)
			if not POS.has(neighbor) or (neighbor != "town" and other != neighbor+str(_act)): continue
			if source > other: continue
			draw_line(_position(key),_position(neighbor),Color("#997f4e"),2.5,true)
	for key in POS:
		var id: String = "town" if key == "town" else key+str(_act)
		var point := _position(key)
		var color := Color("#ffd980") if id == _current else (Color("#8ce9b2") if id in _seen else Color("#80938e"))
		if id == _current:
			draw_colored_polygon(PackedVector2Array([point+Vector2.UP*9,point+Vector2.RIGHT*9,
				point+Vector2.DOWN*9,point+Vector2.LEFT*9]),color)
		elif id in _seen:
			draw_circle(point,7,color,true)
		else:
			draw_arc(point,5,0,TAU,24,color,1.5,true)
		draw_arc(point,12,0,TAU,24,color,1.4,true)
		var caption := World.display_name(id,true)
		var span := minf(154.0,size.x*.19)
		var pt := Vector2(clampf(point.x-span*.5,1.0,size.x-span-1),point.y+27)
		var font_size := 14
		while font_size>10 and Jade.BOLD.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>span:
			font_size -= 1
		draw_string(Jade.BOLD,pt,caption,HORIZONTAL_ALIGNMENT_CENTER,span,font_size,Jade.WHITE)
	# Field-to-field routes continue to neighboring acts (not teleport buttons).
	var field := _position("f")
	if _act > 0:
		draw_line(field+Vector2(-12,0),Vector2(25,field.y),Color("#997f4e"),2,true)
		draw_string(ThemeDB.fallback_font,Vector2(22,field.y-8),"Acto %d" % _act,HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#bdd4c9"))
	if _act < 4:
		draw_line(field+Vector2(12,0),Vector2(size.x-25,field.y),Color("#997f4e"),2,true)
		draw_string(ThemeDB.fallback_font,Vector2(size.x-75,field.y-8),"Acto %d" % (_act+2),HORIZONTAL_ALIGNMENT_LEFT,-1,12,Color("#bdd4c9"))
