extends RefCounted
## Routes become available once an instance is settled. No access to the
## combat path cache, no portal operations, no extra snapshot per cell.
const Routes = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const DungeonView = preload("res://scripts/world/dungeon_view.gd")
const ARROWS := ["→","↘","↓","↙","←","↖","↑","↗"]
var _layout := {}
var _steps := {}
var _goal := Vector2i(-1,-1)

func bind(layout: Dictionary) -> void:
	_layout = layout
	_steps.clear()
	_goal = Vector2i(-1,-1)

func _build(here: Vector2i, goal: Vector2i) -> void:
	_steps.clear()
	_goal = goal
	var path := Routes._path(_layout,here,goal,{})
	for i in path.size():
		var row: Dictionary = path[i]
		var step: Dictionary = path[mini(i+1,path.size()-1)]
		_steps[Vector2i(row.x,row.y)] = {"next":Vector2i(step.x,step.y),"left":path.size()-i-1}

func caption(here: Vector2i, origin: Vector3, back: bool) -> String:
	if _layout.is_empty():
		return ""
	var target: Dictionary = _layout.entrance if back else _layout.exit
	var goal := Vector2i(target.x,target.y)
	if _goal != goal or not _steps.has(here):
		_build(here,goal)
	var label := "Regreso a la entrada" if back else "Portal de salida"
	if not _steps.has(here):
		return label
	var row: Dictionary = _steps[here]
	var next: Vector2i = row.next
	var delta := Vector3(next.x+.5-_layout.width*.5,0,next.y+.5-_layout.height*.5)*DungeonView.TILE - origin
	delta.y = 0
	if here == goal and delta.length() < 1.4:
		return label
	var index := posmod(roundi(atan2(delta.z,delta.x)/(PI/4)),8)
	var distance := delta.length() + maxi(0,row.left-1)*DungeonView.TILE
	return "%s   %s   ~%d m" % [ARROWS[index],label,roundi(distance)]
