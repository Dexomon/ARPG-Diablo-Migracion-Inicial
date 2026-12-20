extends SceneTree
const Api = preload("res://scripts/world_v2/dungeon_layout_act5/abyss.gd")
const Verify = preload("res://tests/world_v2/dungeon_layout_act2/verify.gd")
const Examples = preload("cases.gd")

func _initialize() -> void:
	var errors := Verify.new().run(Api,Examples.CASES)
	for row in Examples.CASES:
		var c := Api.generate(row[0],row[1],70,row[2])
		if c.is_empty():
			errors += 1
			continue
		var hall: Dictionary = c.bossChamber
		if hall.entry not in hall.gates or hall.approach.front()!=hall.entry.inside:
			errors += 1
		if hall.approach.back()!=c.guardian.cell or hall.toExit.front()!=c.guardian.cell:
			errors += 1
		if hall.toExit.back()!=c.layout.exit or c.returnPath.back()!=c.layout.entrance:
			errors += 1
		hall.gates.clear()
		if Api.validate(c):
			errors += 1
	quit(1 if errors else 0)
