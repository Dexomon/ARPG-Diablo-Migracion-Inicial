extends Label
const Readout = preload("receipt_readout.gd")
var _shown := {}
var refreshes := 0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	focus_mode = Control.FOCUS_NONE
	autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

## Mount once in the existing panel; no polling, event subscriptions or input.
func refresh(rewards: Object, activity_id: String = "") -> void:
	var view := Readout.inspect(rewards, activity_id)
	if view == _shown:
		return
	_shown = view
	refreshes += 1
	text = "\n".join(view.lines) + "\n" + view.persistence

func clear() -> void:
	_shown.clear()
	text = ""
