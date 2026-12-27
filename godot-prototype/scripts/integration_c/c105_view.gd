extends "res://scripts/world/dungeon_view.gd"
## Retain the inherited V1 configure() contract. Only this explicit entry
## accepts an independently regenerated forest projection, before _ready.
const Forest = preload("res://scripts/integration_c/c105_forest.gd")

func configure_forest(plan: Dictionary, seed: int, level: int, difficulty: int) -> bool:
	if is_inside_tree() or not _layout.is_empty(): return false
	if not Forest.validate(plan,Forest.PILOT,seed,level,difficulty): return false
	_layout = plan.layout.duplicate(true)
	return true
