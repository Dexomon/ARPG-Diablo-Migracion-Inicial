extends SceneTree
const Workshop = preload("res://scripts/workshop/workshop_authority.gd")
const Inventory = preload("res://scripts/items/inventory.gd")
const Equipment = preload("res://scripts/integration/equipment_stats.gd")
const Bridge = preload("res://scripts/integration/loot_bridge.gd")
var total := 0
var failures := 0
func check(ok: bool, description: String) -> void:
	total += 1
	if ok: print("PASS: " + description)
	else:
		failures += 1
		push_error("FAIL: " + description)
func finish() -> void:
	print("WORKSHOP_SMOKE: ",total-failures,"/",total)
	quit(1 if failures else 0)
func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var workshop = Workshop.new()
	check(not workshop.enable(Inventory.new(), Equipment.new(), "test") and workshop.snapshot().is_empty(), "demo refuses workshop")
	var bridge = Bridge.new()
	var equipment = Equipment.new()
	var inv = Inventory.new()
	var available: bool = bridge.enable() and equipment.enable(bridge) and inv.configure_loot2(bridge) and workshop.enable(inv,equipment,"test-run")
	if "--require-workshop" in OS.get_cmdline_user_args():
		check(available, "workshop dependencies present")
		if not available:
			finish()
			return
	if not available:
		check(not workshop.ready() and workshop.execute("star").is_empty(), "optional core fails closed")
		finish()
		return
	var rows: Array = JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/equipment-reference.json"))
	var pieces := {}
	for row in rows:
		if row.cls == "guerrero" and row.level == 1:
			for req in row.requests:
				var piece: Dictionary = bridge.generate(req.context,req.seed,req.ordinal)
				pieces[piece.slot] = piece
			break
	check(pieces.size() == 7, "known fixture")
	var original: Dictionary = {}
	var base_context: Dictionary = pieces.casco.origin.duplicate(true)
	base_context.rewardId = "workshop-test-socket"
	for seed in range(512):
		var candidate: Dictionary = bridge.generate(base_context, seed, 0)
		if not candidate.is_empty() and candidate.slot == "casco" and candidate.naturalSockets == 0 and candidate.maxSockets > 0 and bridge.can_equip(candidate,"guerrero",1):
			original = candidate
			break
	check(not original.is_empty(), "fixture with empty socket capacity")
	if original.is_empty():
		finish()
		return
	var item_id: String = original.id
	var state := {"level":1,"paragonRank":0}
	check(inv.add(original) and workshop.snapshot().shop.items.size() == 1, "pickup sync")
	check(inv.equip(item_id), "equip fixture")
	var baseline: Dictionary = equipment.evaluate("guerrero",state,inv.equipment())
	var clean: Dictionary = workshop.preview("guerrero",state)
	check(not clean.is_empty() and clean.raw == baseline.raw, "unmodified wrapper matches original stats")
	var initial: Dictionary = workshop.snapshot()
	initial.shop.wallet.gold = 0
	check(workshop.snapshot().shop.wallet.gold == 30000, "defensive copies")
	var current: Dictionary = workshop.snapshot()
	if current.shop.items[0].sockets.is_empty():
		var quote: Dictionary = workshop.quote("add",{"itemId":item_id,"method":"materials"})
		var result: Dictionary = workshop.execute("add",{"itemId":item_id,"method":"materials"},"open")
		check(not result.is_empty() and result.cost == quote.cost and workshop.snapshot().shop.wallet.gold == current.shop.wallet.gold-result.cost.gold, "socket quote and exact debit")
	var insert: Dictionary = workshop.execute("insert",{"itemId":item_id,"index":0,"gemId":"training-ruby-0"},"insert")
	check(not insert.is_empty() and workshop.snapshot().shop.items[0].sockets[0].id == "training-ruby-0", "insert loose gem")
	var gem_preview: Dictionary = workshop.preview("guerrero",state)
	check(not gem_preview.is_empty() and absf(gem_preview.raw.skillDamage-baseline.raw.skillDamage-0.0025)<1e-12, "ruby enters preview exactly once")
	var before: Dictionary = workshop.snapshot()
	check(workshop.execute("star",{"itemId":item_id},"insert").is_empty() and workshop.snapshot() == before, "cross-domain duplicate receipt denied")
	check(workshop.execute("insert",{"itemId":item_id,"index":0,"gemId":"training-ruby-1"}).is_empty() and workshop.snapshot() == before, "occupied slot atomic rejection")
	check(workshop.execute("salvage",{"itemId":item_id}).is_empty() and workshop.snapshot() == before, "equipped salvage denied")
	var star: Dictionary = workshop.execute("star",{"itemId":item_id},"star")
	var after: Dictionary = workshop.preview("guerrero",state)
	check(not star.is_empty() and workshop.inspect(item_id).stars == 1 and absf(after.raw.healthPct-gem_preview.raw.healthPct-.01)<1e-12, "star enters preview once")
	check(inv.equipment().casco == original, "canonical original unchanged")
	check(inv.unequip("casco") and workshop.snapshot().shop.items[0].sockets[0].id == "training-ruby-0", "unequip retains socket")
	before = workshop.snapshot()
	check(workshop.execute("salvage",{"itemId":item_id}).is_empty() and workshop.snapshot() == before, "socketed salvage denied")
	check(not workshop.execute("remove",{"itemId":item_id,"index":0}).is_empty(), "extract gem")
	check(not workshop.execute("combine",{"gemIds":["training-ruby-0","training-ruby-1","training-ruby-2"]},"combine").is_empty(), "combine three equal gems")
	check(workshop.snapshot().shop.loose.size() == 2 and workshop.snapshot().shop.loose.any(func(g):return g.rank == 2), "combined gem rank and conservation")
	check(inv.equip(item_id) and workshop.inspect(item_id).stars == 1, "equip retains history")
	# Fixture rarity may allow or disallow affixes; use a deterministic piece with rolls.
	var gemmed: Dictionary = {}
	base_context.rewardId = "workshop-test-enchant"
	base_context.source = "alijo"
	for seed in range(512):
		var candidate: Dictionary = bridge.generate(base_context, seed, 0)
		if not candidate.is_empty() and candidate.slot == "arma" and not candidate.affixes.is_empty() and bridge.can_equip(candidate,"guerrero",1):
			gemmed = candidate
			break
	check(not gemmed.is_empty(), "fixture with changeable affix")
	if gemmed.is_empty():
		finish()
		return
	check(inv.add(gemmed), "second original")
	var opts: Array = workshop.enchant_options(gemmed.id)
	check(not opts.is_empty(), "available enchant alternatives from Codex catalog")
	if not opts.is_empty():
		var enchant: Dictionary = workshop.execute("enchant",{"itemId":gemmed.id,"index":0,"stat":opts[0]})
		check(not enchant.is_empty() and workshop.inspect(gemmed.id).locked == 0, "enchant locks first index")
		var reforged: Dictionary = workshop.execute("reforge",{"itemId":gemmed.id})
		check(not reforged.is_empty() and workshop.inspect(gemmed.id).piece.affixes[0].stat == opts[0], "reforge preserves lock")
		check(inv.equip(gemmed.id) and not workshop.preview("guerrero",state).is_empty(), "modified affixes accepted by evaluator")
		check(inv.unequip("arma"), "unequip modified weapon")
	check(inv.unequip("casco"), "unequip for salvage")
	check(not workshop.execute("salvage",{"itemId":item_id}).is_empty() and not inv.owns(item_id) and workshop.inspect(item_id).is_empty(), "salvage removes original and history")
	before = workshop.snapshot()
	inv.capacity = inv.bag().size()
	check(workshop.execute("fabricate",{"slot":"arma"}).is_empty() and workshop.snapshot() == before, "capacity rejection no debit")
	inv.capacity = 24
	var craft: Dictionary = workshop.execute("fabricate",{"slot":"arma"})
	check(not craft.is_empty() and inv.bag().size() == 2 and workshop.snapshot().shop.items.size() == 2, "craft adds canonical original")
	var exhausted := false
	for i in 10:
		var old: Dictionary = workshop.snapshot()
		if workshop.execute("fabricate",{"slot":"arma"}).is_empty():
			exhausted = old == workshop.snapshot() and inv.bag().size() < inv.capacity
			break
	check(exhausted, "insufficient training materials reject without mutation")
	before = workshop.snapshot()
	check(workshop.execute("income",{}).is_empty() and workshop.execute("riftXp",{}).is_empty() and workshop.snapshot() == before, "UI cannot grant income or rift XP")
	# Integration through real scene & UI controls.
	var scene = load("res://scenes/arena.tscn").instantiate()
	scene.loot2_requested = true
	root.add_child(scene)
	current_scene = scene
	await process_frame
	check(scene.workshop.ready() and scene.workshop_panel != null and scene.player.stat_preview.mode == "balance_workshop_preview", "arena enables workshop")
	check(scene.workshop_panel.toggle() and not scene.workshop_panel.toggle(), "UI toggle")
	check(scene.inventory.add(original), "canonical ownership signal")
	check(scene.workshop_panel.toggle() and scene.workshop_panel.pieces.item_count == 1,"opening workshop refreshes current ownership")
	scene.workshop_panel.pieces.select(0)
	scene.workshop_panel._inspect()
	check(scene.workshop_panel.details.text.contains("Estrellas: 0/5"), "UI detail")
	scene.workshop_panel._action("star")
	check(scene.workshop.inspect(item_id).stars == 1 and scene.workshop_panel.details.text.contains("Estrellas: 1/5"), "UI action and refresh")
	finish()
