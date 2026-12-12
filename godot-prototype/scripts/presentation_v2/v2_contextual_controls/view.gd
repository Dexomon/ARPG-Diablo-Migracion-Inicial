extends VBoxContainer
const P=preload("res://scripts/presentation_v2/v2_contextual_controls/controls.gd")
var _text:=Label.new()
var _last:Array=[]
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	_text.mouse_filter=Control.MOUSE_FILTER_IGNORE
	_text.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_text.custom_minimum_size.x=180
	add_child(_text)
	hide()
func refresh(screen:String,available:Array,interaction:String="",scale:float=1.0)->void:
	var rows:=P.project(screen,available,interaction)
	if not is_finite(scale):scale=1.0
	_text.add_theme_font_size_override("font_size",ceili(14*clampf(scale,1.0,1.5)))
	visible=not rows.is_empty()
	if rows==_last:return
	_last=rows
	var lines:Array[String]=[]
	for row in rows:lines.append("%s · %s"%[row.binding,row.label])
	_text.text="\n".join(lines)
func clear()->void:
	_last.clear()
	_text.text=""
	hide()
