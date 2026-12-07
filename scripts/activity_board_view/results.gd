extends "board.gd"
const Results=preload("result_panel.gd")
func make_panel()->CanvasLayer:
	return Results.new()

func refresh(v:Dictionary)->bool:
	if not super.refresh(v):return false
	if is_node_ready():ui.update_clock(model)
	return true
