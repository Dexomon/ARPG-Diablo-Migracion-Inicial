extends SceneTree
const Api = preload("res://scripts/world_v2/dungeon_layout_act3/ice.gd")
const Verify = preload("res://tests/world_v2/dungeon_layout_act2/verify.gd")
const Examples = preload("cases.gd")

func _initialize() -> void:
	var errors := Verify.new().run(Api,Examples.CASES)
	var found := 0
	for row in Examples.CASES:
		var c := Api.generate(row[0],row[1],70,row[2])
		if c.is_empty() or c.shortcut.is_empty():
			continue
		found += 1
		var cut: Dictionary = c.shortcut
		var a := Api.Core.at(cut.from)
		var b := Api.Core.at(cut.to)
		var after := Api.Core.Base.Variants._path(c.layout,a,b)
		if after.size()!=cut.cells.size()+2 or cut.savedSteps<=0:
			errors += 1
		for p in cut.cells:
			c.layout.tiles[p.y][p.x] = 1
		var before := Api.Core.Base.Variants._path(c.layout,a,b)
		if before.size()-after.size()!=cut.savedSteps or Api.validate(c):
			errors += 1
	if found==0:
		errors += 1
	quit(1 if errors else 0)
