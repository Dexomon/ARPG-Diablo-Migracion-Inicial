extends SceneTree

const Catalog = preload("res://scripts/items/catalog.gd")
const Item = preload("res://scripts/items/item.gd")
const Inventory = preload("res://scripts/items/inventory.gd")
const Rewards = preload("res://scripts/items/rewards.gd")
const Pickup = preload("res://scripts/items/pickup.gd")
const Chest = preload("res://scripts/items/chest.gd")
var checks := 0
var failures := 0

func verify(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FAIL: " + message)
	else:
		print("PASS: " + message)

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	verify(Catalog.ids().size() == 17 and Catalog.CLASSES.size() == 7, "17 bases / 7 classes")
	verify(Catalog.compatible("mandoble", "guerrero") and not Catalog.compatible("mandoble", "monje"), "weapon restrictions")
	for cls in Catalog.CLASSES:
		verify(Catalog.compatible("casco", cls), "universal armor " + cls)
	var bag = Inventory.new()
	bag.capacity = 2
	var first := Item.make("a", "mandoble")
	verify(Item.valid(first) and not Item.valid({"id":"a"}) and not Item.valid(Item.make("x","invalid")), "schema validation")
	verify(bag.add(first) and not bag.add(first), "duplicate ID rejected")
	first.base_id = "arco"
	verify(bag.bag()[0].base_id == "mandoble", "input isolated")
	var snapshot = bag.bag()
	snapshot[0].base_id = "arco"
	verify(bag.bag()[0].base_id == "mandoble", "snapshot isolated")
	verify(bag.equip("a") and bag.bag().is_empty() and bag.owns("a"), "equip transfers ownership")
	verify(not bag.add(Item.make("a", "casco")), "equipped duplicate rejected")
	verify(bag.add(Item.make("b", "hacha")) and bag.add(Item.make("c", "arco")), "fill bag")
	verify(not bag.add(Item.make("d", "casco")) and not bag.unequip("arma"), "full bag atomic rejection")
	verify(not bag.equip("c"), "incompatible equip rejected")
	verify(bag.equip("b") and bag.equipment().arma.id == "b" and bag.bag().size() == 2 and bag.owns("a"), "atomic swap with full bag")
	var leveled = Inventory.new()
	verify(leveled.add(Item.make("high", "casco", 20)) and not leveled.equip("high"), "level requirement")
	leveled.level = 20
	verify(leveled.equip("high") and leveled.unequip("casco"), "equip and unequip")
	var scene = load("res://scenes/arena.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	var chest = null
	for obj in get_nodes_in_group("interactables"):
		if obj is Chest:
			chest = obj
	verify(chest != null, "chest spawned")
	verify(not chest.interact(scene.inventory, Vector3(100, 0, 0)), "remote chest rejected")
	scene.player.global_position = chest.global_position + Vector3(0, 0.1, 0)
	verify(scene._interact() and chest.opened, "nearby chest grants item")
	verify(not scene._interact() and scene.inventory.bag().size() == 1, "chest no repeat")
	var enemy = get_nodes_in_group("enemies")[0]
	var origin: Vector3 = enemy.global_position
	enemy.receive_hit(1000)
	var drop = null
	for obj in get_nodes_in_group("interactables"):
		if obj is Pickup:
			drop = obj
	verify(drop != null and drop.payload == Rewards.enemy_drop(enemy.get_instance_id(), false), "enemy drops item")
	scene.player.global_position = origin
	verify(scene._interact() and drop.collected, "pick up near enemy")
	verify(not drop.interact(scene.inventory, origin), "pickup cannot duplicate")
	# Closed inventory deliberately defers expensive grid refresh; reopening
	# must show both committed item instances, not merely a stale hidden list.
	verify(scene.inventory.bag().size() == 2,"two committed items")
	verify(scene.inventory_panel.toggle() and scene.inventory_panel.bag_list.item_count == 2,"opened inventory synced")
	var shown: Array=[]
	for idx in range(scene.inventory_panel.bag_list.item_count):
		shown.append(scene.inventory_panel.bag_list.get_item_metadata(idx))
	verify(scene.inventory.bag().all(func(item): return item.id in shown),"UI displays exact owned IDs")
	verify(not scene.inventory_panel.toggle(),"inventory closes")
	print("INVENTORY_SMOKE: ", checks-failures, "/", checks)
	quit(0 if failures == 0 else 1)
