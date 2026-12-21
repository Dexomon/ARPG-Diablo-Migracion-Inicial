extends SceneTree
const Book = preload("res://scripts/integration_c/encargo_durability.gd")
const Inventory = preload("res://scripts/items/inventory.gd")
var errors := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		errors += 1
		push_error(label)

func _initialize() -> void:
	call_deferred("_exercise")

func _exercise() -> void:
	var dir := "user://tests/repair-"+Crypto.new().generate_random_bytes(10).hex_encode()
	var inv := Inventory.new()
	var a := Inventory.Item.make("qa-a","casco")
	var b := Inventory.Item.make("qa-b","botas")
	var spare := Inventory.Item.make("qa-c","casco")
	check(inv.add(a) and inv.add(b) and inv.add(spare),"fixtures")
	check(inv.equip(a.id) and inv.equip(b.id),"equip")
	var equipment := inv.equipment()
	var before := equipment.duplicate(true)
	var book := Book.new()
	book.configure(dir,"hero")
	check(not book.pay({},{}),"empty")
	check(not book.quote({"a":a,"b":a}).has("after"),"duplicate")
	var stale := book.quote(equipment)
	check(not book.pay({"casco":a},stale),"swap")
	for i in 10:
		var offer := book.quote(equipment)
		check(book.pay(equipment,offer),"payment")
		check(not book.pay(equipment,offer),"replay")
		book = Book.new()
		book.configure(dir,"hero")
		check(book.condition(a.id)==90-i*10 and book.condition(b.id)==90-i*10,"restore")
		check(book.condition(spare.id)==100 and before==equipment,"bag and originals")
	check(not book.quote(equipment).has("after"),"exhausted")
	var other := Book.new()
	other.configure(dir,"wrong")
	check(other.blocked,"foreign owner")
	check(book.repair(inv) and not book.worn(inv),"repair")
	var file := FileAccess.open(dir.path_join("item_condition.json"),FileAccess.WRITE)
	file.store_string("{")
	file.close()
	book.configure(dir,"hero")
	check(book.blocked and not book.pay(equipment,stale),"damaged ledger")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dir.path_join("item_condition.json")))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(dir))
	var arena = load("res://scenes/arena.tscn").instantiate()
	arena.checkpoints_enabled = false
	arena.calibrated_requested = true
	arena.start_in_refuge = false
	root.add_child(arena)
	await physics_frame
	check(arena.calibrated,"assembled build required")
	arena.player.health.damage(arena.player.health.maximum)
	arena._present_defeat()
	check(arena._defeat_panel.panel.visible and paused,"choice paused")
	var origin: Vector3 = arena.player.global_position
	var starting: Dictionary = arena.inventory.equipment()
	check(not starting.is_empty(),"starter equipment")
	arena._choose_revive(true)
	arena._choose_revive(true)
	check(arena.player.health.alive() and not paused and arena.player.global_position==origin,"revived on spot")
	for item in starting.values():
		check(arena.inventory.condition_book.condition(item.id)==90,"charge once")
	arena.player.health.damage(arena.player.health.maximum)
	arena._present_defeat()
	arena._choose_revive(false)
	for item in starting.values():
		check(arena.inventory.condition_book.condition(item.id)==90,"free return")
	check(arena.player.health.alive() and arena.in_refuge and not paused,"refuge")
	arena.free()
	print("DEFEAT errors ",errors)
	quit(1 if errors else 0)
