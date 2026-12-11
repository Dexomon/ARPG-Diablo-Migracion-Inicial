extends SceneTree
const Profile = preload("res://scripts/character/character_profile.gd")
const Store = preload("res://scripts/character/profile_store.gd")
const Inventory = preload("res://scripts/items/inventory.gd")
const Progression = preload("res://scripts/progression/progression.gd")
const Loot = preload("res://scripts/integration/loot_bridge.gd")
const Equipment = preload("res://scripts/integration/equipment_stats.gd")
const Workshop = preload("res://scripts/workshop/workshop_authority.gd")
var total := 0
var failures := 0
func verify(ok: bool, label: String) -> void:
	total += 1
	if ok: print("PASS: " + label)
	else:
		failures += 1
		push_error("FAIL: " + label)
func finish() -> void:
	print("CHARACTER_PROFILE: ",total-failures,"/",total)
	quit(1 if failures else 0)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var progress = Progression.new()
	progress.grant("event-1",1234.5)
	var restored = Progression.new()
	var wire: Dictionary = JSON.parse_string(JSON.stringify(progress.export_state(),"",false,true))
	verify(restored.restore_state(wire) and restored.snapshot() == progress.snapshot(),"XP and receipts JSON roundtrip")
	verify(restored.grant("event-1",50).is_empty(),"receipt cannot be reused")
	wire.level += 1
	verify(not Progression.new().restore_state(wire),"forged level rejected")
	var store = Store.new()
	store.directory = "user://tests/character-" + Crypto.new().generate_random_bytes(8).hex_encode()
	verify(store.candidates().is_empty() and not store.has_files(),"isolated empty store")
	verify(store.save({"test":1}) and store.save({"test":2}),"two-slot writes")
	var entries: Array = store.candidates()
	verify(entries.size() == 2 and entries[0].profile.test == 2 and entries[0].sequence == 2,"latest selected")
	var file := FileAccess.open(store._path(entries[0].slot),FileAccess.WRITE)
	file.store_string("corrupt")
	file.close()
	verify(store.candidates().size() == 1 and store.candidates()[0].profile.test == 1,"corrupt latest fallback")
	verify(store.save({"test":3},store.candidates()[0].slot) and store.candidates().size() == 2 and store.candidates()[0].profile.test == 3,"recovery preserves last good")
	var loot = Loot.new()
	var equipment = Equipment.new()
	if not loot.enable() or not equipment.enable(loot):
		verify(Profile.reconstruct({},loot,equipment,"missing").is_empty(),"no core cannot restore")
		finish()
		return
	var scene = load("res://scenes/arena.tscn").instantiate()
	scene.calibrated_requested = true
	# test directories unique; do not access user's actual checkpoint
	scene.profile_store.directory = store.directory.path_join("integration")
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	scene.player.set_physics_process(false)
	for enemy in get_nodes_in_group("enemies"): enemy.set_physics_process(false)
	if not scene.calibrated:
		verify(false,"calibrated dependencies present")
		finish()
		return
	var weapon: Dictionary = scene.inventory.equipment().arma
	scene.workshop.execute("star",{"itemId":weapon.id},"profile-star")
	scene.player.progression.grant("profile-xp",1900.75)
	scene.next_difficulty = 2
	verify(scene.workshop.set_favorite(weapon.id,true) and not scene.workshop.set_favorite("foreign-instance",true),"favorite only exact owned ID")
	verify(scene.save_character(),"Arena saves validated character")
	var loaded: Dictionary = scene.profile_store.candidates()[0].profile
	var next: Dictionary = Profile.reconstruct(loaded,loot,equipment,"fresh-run")
	verify(not next.is_empty(),"semantic reconstruction from JSON")
	if next.is_empty():
		finish()
		return
	verify(next.progression.snapshot() == scene.player.progression.snapshot(),"all XP fields retained")
	verify(next.inventory.equipment() == scene.inventory.equipment() and next.inventory.bag() == scene.inventory.bag(),"canonical inventory retained")
	verify(next.workshop.snapshot() == scene.workshop.snapshot(),"wallet, gems, affixes and receipts retained")
	verify(next.workshop.favorite_ids()==[weapon.id] and next.workshop.is_favorite(weapon.id),"favorite persists with same canonical instance")
	var invalid_favorites:=loaded.duplicate(true)
	invalid_favorites.favoriteIds=[weapon.id,"unknown"]
	verify(Profile.reconstruct(invalid_favorites,loot,equipment,"bad-favorites").is_empty(),"foreign favorite rejects checkpoint")
	invalid_favorites.favoriteIds=[weapon.id,weapon.id]
	verify(Profile.reconstruct(invalid_favorites,loot,equipment,"duplicate-favorites").is_empty(),"duplicate favorite rejects checkpoint")
	var old_profile:=loaded.duplicate(true)
	old_profile.erase("favoriteIds")
	var old_restored:=Profile.reconstruct(old_profile,loot,equipment,"legacy-favorites")
	verify(not old_restored.is_empty() and old_restored.workshop.favorite_ids().is_empty(),"old checkpoint without favorites compatible")
	verify(next.workshop.execute("star",{"itemId":weapon.id},"profile-star").is_empty(),"saved workshop receipt retained")
	verify(next.difficulty == 2,"next difficulty retained")
	var corrupt := loaded.duplicate(true)
	corrupt.inventory.equipment.arma.affixes = [{"fake":99}]
	verify(Profile.reconstruct(corrupt,loot,equipment,"bad").is_empty(),"edited canonical loot rejected")
	corrupt = loaded.duplicate(true)
	corrupt.workshop.shop.items = []
	verify(Profile.reconstruct(corrupt,loot,equipment,"bad").is_empty(),"missing wrapper rejected")
	corrupt = loaded.duplicate(true)
	corrupt.workshop.shop.receipts.append("profile-star")
	verify(Profile.reconstruct(corrupt,loot,equipment,"bad").is_empty(),"cross-domain receipt collision rejected")
	corrupt = loaded.duplicate(true)
	corrupt.core = "incompatible"
	verify(Profile.reconstruct(corrupt,loot,equipment,"bad").is_empty(),"incompatible schema rejected")
	# Load into a second actual scene (old arena is disposed; no profile reset).
	var directory: String = scene.profile_store.directory
	root.remove_child(scene)
	scene.queue_free()
	var new_scene = load("res://scenes/arena.tscn").instantiate()
	new_scene.calibrated_requested = true
	new_scene.profile_store.directory = directory
	root.add_child(new_scene)
	current_scene = new_scene
	await physics_frame
	verify(new_scene.calibrated and new_scene.difficulty == 2 and new_scene.player.progression.snapshot() == next.progression.snapshot(),"actual new expedition restores character")
	verify(new_scene.inventory.equipment() == next.inventory.equipment() and new_scene.workshop.snapshot() == next.workshop.snapshot(),"new arena no free duplicate starter kit")
	verify(new_scene.workshop.is_favorite(weapon.id),"actual reopened arena restores favorite")
	verify(new_scene._run_id != scene._run_id if is_instance_valid(scene) else true,"new encounter namespace")
	verify(new_scene.player.health.current == new_scene.player.health.maximum and new_scene.session.kills == 0,"fresh arena transient state")
	var enemies := get_nodes_in_group("enemies")
	verify(enemies[0].encounter_profile.difficultyIndex == 2 and enemies[0].encounter_profile.level == new_scene.inventory.level,"next run difficulty and level snapshot")
	finish()
