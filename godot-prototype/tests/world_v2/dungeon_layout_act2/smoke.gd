extends SceneTree
const Api = preload("res://scripts/world_v2/dungeon_layout_act2/ash.gd")
const Verify = preload("res://tests/world_v2/dungeon_layout_act2/verify.gd")
const Examples = preload("cases.gd")

func _initialize() -> void:
	var errors := Verify.new().run(Api,Examples.CASES)
	quit(1 if errors else 0)
