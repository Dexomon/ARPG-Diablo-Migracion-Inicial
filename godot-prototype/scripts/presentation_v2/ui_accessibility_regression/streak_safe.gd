extends "res://scripts/presentation_v2/kill_streak_view/streak_view.gd"
func _ready()->void:
	super._ready()
	_heading.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	_time.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
