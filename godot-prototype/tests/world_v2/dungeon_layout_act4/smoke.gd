extends SceneTree
const Api = preload("res://scripts/world_v2/dungeon_layout_act4/citadel.gd")
const Verify = preload("res://tests/world_v2/dungeon_layout_act2/verify.gd")
const Examples = preload("cases.gd")

func _initialize() -> void:
	var errors := Verify.new().run(Api,Examples.CASES)
	var types := {}
	for row in Examples.CASES:
		var c := Api.generate(row[0],row[1],70,row[2])
		if c.is_empty():
			errors += 1
			continue
		for branch in c.branches:
			types[branch.through] = true
			var route: Array = branch.galleryPath
			var end: Dictionary = branch.mouths.back() if branch.through else branch.cells.back()
			if route.front()!=branch.mouths.front() or route.back()!=end:
				errors += 1
			for p in route.slice(1,-1):
				if not p in branch.cells:
					errors += 1
		c.branches[0].galleryPath.clear()
		if Api.validate(c):
			errors += 1
	if types.size()!=2:
		errors += 1
	quit(1 if errors else 0)
