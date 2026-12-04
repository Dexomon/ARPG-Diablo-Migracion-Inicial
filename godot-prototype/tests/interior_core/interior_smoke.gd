extends SceneTree
const Cat = preload("res://scripts/interior_core/interior_catalog.gd")
const Services = preload("res://scripts/interior_core/service_catalog.gd")
const Gen = preload("res://scripts/interior_core/interior_generator.gd")
const Validator = preload("res://scripts/interior_core/interior_validator.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
var checks := 0
var failed := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed += 1
		printerr("FAIL ", label)
func _initialize() -> void:
	check(Cat.list_interiors().size() == 4 and Cat.get_interior("h0").is_empty(), "known interiors")
	check(Gen.generate("town", 0).is_empty() and Gen.generate("i0", -1).is_empty() and Gen.generate("i0", 4294967296).is_empty(), "invalid generator")
	check(Services.get_service("unknown").is_empty() and Services.list_for_npc("unknown").is_empty(), "invalid services")
	var npc_ids := {}
	var service_ids := {}
	for entry in Cat.list_interiors():
		check(World.list_neighbors(entry.id) == ["town"], "one world return")
		for marker in entry.services:
			check(not npc_ids.has(marker.id), "unique npc")
			npc_ids[marker.id] = true
			for svc in Services.list_for_npc(marker.id):
				check(svc.npcId == marker.id and not service_ids.has(svc.id), "unique service")
				service_ids[svc.id] = true
		var unique := {}
		for seed_value in range(256):
			var layout := Gen.generate(entry.id, seed_value)
			check(Validator.validate(layout), "layout BFS " + entry.id)
			check(layout == Gen.generate(entry.id, seed_value), "determinism")
			unique[str(layout.props)] = true
		check(unique.size() > 240, "variety")
		var valid := Gen.generate(entry.id, 4294967295)
		check(Validator.validate(valid), "max seed")
		var bad := valid.duplicate(true)
		bad.tiles[0][1] = 0
		check(not Validator.validate(bad), "extra door")
		bad = valid.duplicate(true)
		bad.tiles[bad.exit.y][bad.exit.x] = 1
		check(not Validator.validate(bad), "closed exit")
		bad = valid.duplicate(true)
		bad.services[0].serviceId = "unknown"
		check(not Validator.validate(bad), "invalid service")
		bad = valid.duplicate(true)
		bad.props[0].x = bad.services[0].x
		bad.props[0].y = bad.services[0].y
		check(not Validator.validate(bad), "overlap")
		bad = valid.duplicate(true)
		bad.props[1].id = bad.props[0].id
		check(not Validator.validate(bad), "duplicate ID")
		bad = valid.duplicate(true)
		bad.width = 65
		check(not Validator.validate(bad), "cap")
		bad = valid.duplicate(true)
		var untyped_row: Array = []
		for cell in bad.tiles[1]: untyped_row.append(cell)
		untyped_row[1] = 0.0
		bad.tiles[1] = untyped_row
		check(not Validator.validate(bad), "strict type")
		bad = valid.duplicate(true)
		bad.props[0].x = -1
		check(not Validator.validate(bad), "bounds")
		bad = valid.duplicate(true)
		for x in range(1, bad.width - 1): bad.tiles[bad.height - 3][x] = 1
		check(not Validator.validate(bad), "blocked connectivity")
		check(Validator.validate(valid), "copies")
	check(npc_ids.size() == 9 and service_ids.size() == 16, "catalog coverage")
	var copy := Cat.get_interior("i0")
	copy.services[0].id = "bad"
	check(Cat.get_interior("i0").services[0].id == "herrero", "catalog copy")
	seed(12345)
	var first := randi()
	Gen.generate("i0", 42)
	var second := randi()
	seed(12345)
	check(randi() == first and randi() == second, "global RNG untouched")
	print("INTERIOR_CORE: ", checks, " checks; ", failed, " failures")
	quit(1 if failed else 0)
