extends SceneTree
const Baseline = preload("res://scripts/presentation_v2/live_playtest_baseline/baseline.gd")
func _initialize() -> void:
	var b = Baseline.new()
	assert(b.snapshot().cases.size() == 12)
	assert(b.record("ranged", "passed"))
	assert(not b.record("player_name", "passed"))
	assert(not b.record("loot", "maybe"))
	assert(b.snapshot().cases.ranged == "passed")
	b.clear()
	assert(b.snapshot().cases.ranged == "not_run")
	quit()
