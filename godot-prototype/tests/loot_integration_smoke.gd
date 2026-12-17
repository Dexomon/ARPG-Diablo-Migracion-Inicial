extends SceneTree
const Bridge = preload("res://scripts/integration/loot_bridge.gd")
const Issuer = preload("res://scripts/integration/reward_issuer.gd")
const Equipment = preload("res://scripts/integration/equipment_stats.gd")
const Inventory = preload("res://scripts/items/inventory.gd")
const Item = preload("res://scripts/items/item.gd")
const Chest = preload("res://scripts/items/chest.gd")
const Pickup = preload("res://scripts/items/pickup.gd")
var checks := 0
var failures := 0

func verify(ok: bool, name: String) -> void:
	checks += 1
	if ok: print("PASS: " + name)
	else:
		failures += 1
		push_error("FAIL: " + name)

func _initialize() -> void:
	call_deferred("_run")

func finish() -> void:
	print("LOOT_INTEGRATION: ", checks-failures, "/", checks)
	quit(1 if failures else 0)

func _run() -> void:
	var bridge = Bridge.new()
	var enabled: bool = bridge.enable()
	var require_core := "--require-loot" in OS.get_cmdline_user_args()
	if require_core:
		verify(enabled, "required Loot 2.0 API present")
		if not enabled:
			finish()
			return
	var scene = load("res://scenes/arena.tscn").instantiate()
	scene.loot2_requested = true
	scene.calibrated_requested = false
	scene.checkpoints_enabled = false
	scene.start_in_refuge = false
	# Fixed training XP/HP fixture; calibrated combat has separate live suites.
	var original_calibrated = ProjectSettings.get_setting("edran/calibrated_combat",false)
	ProjectSettings.set_setting("edran/calibrated_combat",false)
	root.add_child(scene)
	ProjectSettings.set_setting("edran/calibrated_combat",original_calibrated)
	current_scene = scene
	await physics_frame
	verify(not scene.calibrated and not scene._save_allowed, "isolated training loot fixture")
	for enemy in get_nodes_in_group("enemies"):
		enemy.set_physics_process(false)
	if not enabled:
		verify(scene.inventory.mode() == "unavailable", "explicit missing dependency fails closed")
		verify(not scene.inventory.add(Item.make("fake", "casco")), "no silent demo substitution")
		get_nodes_in_group("enemies")[0].receive_hit(1000)
		verify(get_nodes_in_group("interactables").filter(func(n): return n is Pickup).is_empty(), "missing core issues no fake drop")
		verify(scene.player.progression.snapshot().xp == 600, "demo XP remains separate")
		finish()
		return
	verify(scene.inventory.mode() == "loot2" and scene.player.stat_preview.mode in ["balance_equipped","balance_workshop_preview"], "real mode enabled and real preview")
	var issuer = Issuer.new(bridge, "test-run", 123)
	var piece: Dictionary = issuer.issue("first", "normal", 1, "guerrero", 1)
	verify(bridge.valid(piece) and issuer.has_receipt("first"), "validated reward")
	verify(issuer.issue("first", "jefe", 70, "guerrero", 70).is_empty() and issuer.count() == 1, "same reward ID never rerolls")
	verify(issuer.issue("bad", "normal", 72, "guerrero", 1).is_empty() and not issuer.has_receipt("bad"), "invalid context no receipt")
	verify(issuer.issue("bad", "normal", 1, "guerrero", 1).size() > 0, "valid retry")
	verify(bridge.generate(piece.origin, 1.5).is_empty() and bridge.generate(piece.origin, 1, -1).is_empty(), "reject fractional/invalid seed before typed calls")
	var inventory = Inventory.new()
	verify(inventory.configure_loot2(bridge) and not inventory.configure_loot2(bridge), "select inventory mode once")
	verify(not inventory.add(Item.make("fake", "casco")), "demo schema rejected by real inventory")
	verify(not Inventory.new().add(piece), "real schema rejected by demo inventory")
	verify(inventory.add(piece) and not inventory.add(piece), "real item duplicate")
	var alternate_seed: Dictionary = bridge.generate(piece.origin, int(piece.origin.seed)+1, piece.origin.ordinal)
	verify(bridge.valid(alternate_seed) and alternate_seed.id == piece.id and not inventory.add(alternate_seed), "same identity with another seed rejected")
	verify(inventory.details_for(piece).contains("Engarces naturales") and inventory.details_for(piece).contains(piece.displayRarity), "inspect canonical item")
	var forged: Dictionary = piece.duplicate(true)
	forged.ilvl += 1
	verify(not bridge.valid(forged) and not inventory.add(forged), "tampered piece rejected")
	var bag_snapshot: Array = inventory.bag()
	bag_snapshot[0].ilvl = 99
	verify(inventory.bag()[0].ilvl == piece.ilvl, "copies isolate stored canonical piece")
	var evaluator = Equipment.new()
	verify(evaluator.enable(bridge), "Power and Character APIs present")
	var rows: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/equipment-reference.json"))
	var parity := true
	var all_slots := true
	var comparison_count := 0
	var first_build: Dictionary = {}
	var high_piece: Dictionary = {}
	var foreign_weapon: Dictionary = {}
	for row in rows:
		var equipped := {}
		for request in row.requests:
			var generated: Dictionary = bridge.generate(request.context, request.seed, request.ordinal)
			if generated.is_empty():
				parity = false
				continue
			equipped[generated.slot] = generated
		all_slots = all_slots and equipped.size() == 7
		var actual: Dictionary = evaluator.evaluate(row.cls, {"level":int(row.level),"paragonRank":0}, equipped)
		if actual.is_empty():
			parity = false
			continue
		for category in ["raw","effective"]:
			for key in row[category]:
				comparison_count += 1
				var expected: float = row[category][key]
				parity = parity and actual[category].has(key) and absf(actual[category][key] - expected) <= 1e-12 * maxf(1.0,absf(expected))
		if row.cls == "guerrero" and row.level == 1:
			first_build = equipped
		if row.cls == "guerrero" and row.level == 70:
			high_piece = equipped.arma
		if row.cls == "monje" and row.level == 1:
			foreign_weapon = equipped.arma
	verify(rows.size() == 28 and all_slots and parity, "28 complete builds / %d numeric comparisons vs JS" % comparison_count)
	verify(not first_build.is_empty() and not high_piece.is_empty() and not foreign_weapon.is_empty(), "fixtures available")
	if not first_build.is_empty():
		var gear_inventory = Inventory.new()
		gear_inventory.configure_loot2(bridge)
		var actual = evaluator.evaluate("guerrero", {"level":1,"paragonRank":0}, {})
		verify(gear_inventory.add(first_build.arma) and gear_inventory.equip(first_build.arma.id), "canonical equip")
		var with_weapon = evaluator.evaluate("guerrero", {"level":1,"paragonRank":0}, gear_inventory.equipment())
		verify(with_weapon.effective.weapon > actual.effective.weapon and with_weapon.effective.attacksPerSecond >= 0.5, "weapon contributes once")
		verify(gear_inventory.unequip("arma") and evaluator.evaluate("guerrero", {"level":1,"paragonRank":0}, gear_inventory.equipment()) == actual, "unequip removes sources")
		verify(gear_inventory.add(high_piece) and not gear_inventory.equip(high_piece.id), "canonical required level")
		verify(gear_inventory.add(foreign_weapon) and not gear_inventory.equip(foreign_weapon.id), "canonical class gate")
		verify(evaluator.evaluate("guerrero", {"level":1,"paragonRank":0}, {"anillo":first_build.arma}).is_empty(), "slot substitution rejected")
		verify(evaluator.evaluate("guerrero", {"level":1,"paragonRank":0}, {"arma":high_piece}).is_empty(), "ineligible stats rejected")
		gear_inventory.capacity = gear_inventory.bag().size()
		verify(gear_inventory.equip(first_build.arma.id) and gear_inventory.bag().size() == gear_inventory.capacity-1, "full bag allows equip")
	# Actual scene: chest generation happens once even if inventory is full.
	var chest: Node3D
	for obj in get_nodes_in_group("interactables"):
		if obj is Chest: chest = obj
	scene.inventory.capacity = 0
	verify(not chest.interact(scene.inventory, chest.global_position) and not chest.opened and scene.reward_issuer.count() == 1, "full chest claim retains reward")
	var cached: Dictionary = chest._cached_payload.duplicate(true)
	scene.inventory.capacity = 24
	verify(chest.interact(scene.inventory, chest.global_position) and chest.opened and scene.inventory.bag()[0] == cached, "retry chest same piece")
	verify(not chest.interact(scene.inventory,chest.global_position) and scene.reward_issuer.count() == 1, "chest cannot duplicate")
	var initial = scene.player.progression.snapshot()
	var enemies := get_nodes_in_group("enemies")
	var first = enemies[0]
	first.receive_hit(1000)
	var pickup: Node3D
	for obj in get_nodes_in_group("interactables"):
		if obj is Pickup: pickup = obj
	verify(pickup != null and bridge.valid(pickup.payload) and pickup.payload.origin.playerLevel == initial.level, "real enemy loot generated with pre-reward level")
	verify(scene.player.progression.snapshot().xp == 600, "XP authority preserved")
	scene._on_enemy_defeated(first)
	verify(scene.reward_issuer.count() == 2 and scene.session.kills == 1, "duplicated defeat rejected")
	var previous_position:Vector3=scene.player.global_position
	scene.player.global_position=pickup.global_position+Vector3(0,.1,0)
	scene._interaction_prompt()
	var bag_before:Dictionary=scene.inventory.export_state()
	scene._tick_pickup_presentation(scene.PICKUP_PRESENTATION_INTERVAL)
	var loot_label:Label=scene.hud._ground_loot
	var pickup_id:String=pickup.payload.id
	verify(loot_label.visible and loot_label.text.contains("Botín cercano: 1") and loot_label.text.contains(pickup.payload.displayRarity) and scene._ground_selected==pickup,"real E selection and canonical rarity in nearby loot HUD")
	var first_view:Dictionary=scene._ground_view_cache.get(pickup_id,{})
	scene._tick_pickup_presentation(scene.PICKUP_PRESENTATION_INTERVAL)
	verify(not first_view.is_empty() and is_same(scene._ground_view_cache.get(pickup_id),first_view) and scene.inventory.export_state()==bag_before,"cached verified view reused without changing authority")
	var tampered:Dictionary=pickup.payload.duplicate(true)
	tampered.ilvl+=1
	verify(scene._ground_verified_view(tampered).is_empty(),"cache rejects changed canonical payload")
	scene.inventory.capacity = scene.inventory.bag().size()
	var blocked:Dictionary=scene._interaction_prompt()
	scene._tick_pickup_presentation(scene.PICKUP_PRESENTATION_INTERVAL)
	verify(not blocked.get("available",true) and loot_label.text.contains("Mochila llena"),"full inventory and E blocked agree")
	verify(not pickup.interact(scene.inventory, pickup.global_position) and not pickup.collected, "full bag preserves pickup")
	scene.inventory.capacity = 24
	verify(pickup.interact(scene.inventory,pickup.global_position) and not pickup.interact(scene.inventory,pickup.global_position), "real pickup unique")
	scene._interaction_prompt()
	scene._tick_pickup_presentation(scene.PICKUP_PRESENTATION_INTERVAL)
	verify(not loot_label.visible and loot_label.text.is_empty() and not scene._ground_view_cache.has(pickup_id),"collection clears presentation and stale cache")
	scene.player.global_position=previous_position
	for i in range(1,enemies.size()):
		enemies[i].receive_hit(1000)
	for enemy in get_nodes_in_group("enemies"):
		if enemy.boss: enemy.receive_hit(1000)
	verify(scene.reward_issuer.count() == 5 and scene.session.gold == 105 and scene.session.kills == 4 and scene.player.progression.snapshot().level == 2, "complete real rewards and XP")
	# Use a deterministic eligible fixture instead of relying on the random scene drops.
	verify(scene.inventory.add(first_build.casco) and scene.inventory.equip(first_build.casco.id)
		and scene.player.stat_preview.equipmentCount == 1, "scene equipment updates actual stat preview")
	scene.inventory_panel.toggle()
	var visible_gear: bool=false
	for index in range(scene.inventory_panel.gear_list.item_count):
		if scene.inventory_panel.gear_list.get_item_metadata(index)=="casco":
			visible_gear=scene.inventory_panel.gear_list.get_item_tooltip(index).contains("Engarces naturales")
	verify(visible_gear,"opened inventory shows canonical helmet tooltip")
	scene.inventory_panel.toggle()
	await process_frame
	await process_frame
	verify(scene.hud.stats_label.text.contains("Balance equipado") and scene.player.health.maximum == 100, "HUD truthful and combat unchanged")
	scene._dispose_world()
	verify(not loot_label.visible and scene._ground_view_cache.is_empty() and scene._ground_selected==null,"world teardown clears loot readout")
	finish()
