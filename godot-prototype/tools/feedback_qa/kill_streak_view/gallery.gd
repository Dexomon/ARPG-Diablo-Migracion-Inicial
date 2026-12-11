extends Control
const Widget=preload("res://scripts/presentation_v2/kill_streak_view/streak_view.gd")
func _ready()->void:
	var stack:=VBoxContainer.new()
	stack.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	add_child(stack)
	for i in range(5):
		var view:=Widget.new()
		stack.add_child(view)
		view.consume({"visitId":"gallery/"+str(i),"sequence":0,"confirmed":true,"count":Widget.LEVELS[i],"remaining":5.0-i*.7,"multiplier":1.0+i*.6})
