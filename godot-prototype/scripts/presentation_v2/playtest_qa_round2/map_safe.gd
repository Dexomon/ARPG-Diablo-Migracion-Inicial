extends "res://scripts/presentation_v2/map_presentation/map_view.gd"
## Draw only; inherited disclosure model is unchanged.
const LEGEND=["Puerta · Paso · Evento","Lugar · Jugador · Región"]
func legend_lines(width:float)->Dictionary:
	var font:=ThemeDB.fallback_font
	var font_size:=12
	var full:=LEGEND[0]+" · "+LEGEND[1]
	if font.get_string_size(full,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x<=width-16: return {"lines":[full],"fontSize":font_size}
	while font_size>9 and maxf(font.get_string_size(LEGEND[0],HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x,font.get_string_size(LEGEND[1],HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x)>width-16: font_size-=1
	return {"lines":LEGEND.duplicate(),"fontSize":font_size}
func _draw()->void:
	super._draw()
	var data:=legend_lines(size.x)
	var fg:=Color.WHITE if _contrast else Color("#d7c4a0")
	draw_rect(Rect2(0,size.y-36,size.x,36),Color("#101010"))
	var y:=size.y-20 if data.lines.size()==1 else size.y-22
	for line in data.lines:
		draw_string(ThemeDB.fallback_font,Vector2(8,y),line,HORIZONTAL_ALIGNMENT_LEFT,maxf(0.0,size.x-16),data.fontSize,fg)
		y+=14
