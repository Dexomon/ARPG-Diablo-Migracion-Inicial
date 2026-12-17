extends Label
const Readout = preload("ground_readout.gd")
var _previous := ""
func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	focus_mode=Control.FOCUS_NONE
	autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
func refresh(view:Dictionary)->void:
	var next:=Readout.caption(view)
	if next!=_previous:
		_previous=next
		text=next
	visible=not next.is_empty()
func clear()->void:
	_previous=""
	text=""
	hide()

# Fits the existing gameplay HUD without adding a second interaction panel.
func refresh_compact(view:Dictionary)->void:
	var next:=Readout.compact_caption(view)
	if next!=_previous:
		_previous=next
		text=next
	visible=not next.is_empty()
