extends SceneTree
const P=preload("res://scripts/presentation_v2/v2_adventure_board/board.gd")
func _initialize()->void:
	var rows:Array[Dictionary]=[{"type":"contract","act":1},{"type":"rift","act":2},{"type":"extreme_rift","act":null}]
	assert(P.filter(rows,"all",-1).size()==3)
	assert(P.filter(rows,"rift",2).size()==1)
	assert(P.filter(rows,"all",0).is_empty())
	assert(P.project({"confirmed":false},{}).is_empty())
	quit()
