extends "res://scripts/activity_board_view/board.gd"
const Fixture=preload("fixture.gd")
func _ready()->void:
	super._ready()
	configure(Fixture.model())
	ui.heading.text="DEMO · Tablero de expediciones"
	action_requested.connect(func(_r):ui.detail.text="DEMO · Intención recibida")
