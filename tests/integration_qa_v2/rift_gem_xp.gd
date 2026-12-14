extends SceneTree

const Scene = preload("res://tools/world_v2/combat_preview.tscn")
const Checkpoint = preload("res://scripts/integration/world_v2_character_checkpoint.gd")
const Rewards = preload("res://scripts/integration/world_v2_rewards.gd")
const Run = preload("res://scripts/activities/rift_run.gd")
const Catalog = preload("res://scripts/activities/activity_catalog.gd")
const GEM = "coloso/único"
const SECOND = "pulso/2"
const HUB = "hub/act-4"

var checks := 0
var failures := 0
var notifications := 0
var completed := false
var extra_runs_completed := false

func check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
	return ok

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	var scene := Scene.instantiate()
	scene.checkpoint_directory = Checkpoint.TEST_PREFIX + Crypto.new().generate_random_bytes(8).hex_encode()
	root.add_child(scene)
	await process_frame
	scene._reward_mode.button_pressed = true
	scene._level70.button_pressed = true
	for i in scene._regions.size():
		if scene._regions[i].id == HUB:
			scene._choice.select(i)
			scene._load_region()
			break
	if check(is_instance_valid(scene._rewards), "112A economy enabled"):
		_exercise(scene)
	check(completed and extra_runs_completed, "all stages reached")
	for slot in 2:
		DirAccess.remove_absolute(scene._checkpoint._store._path(slot))
	DirAccess.remove_absolute(scene.checkpoint_directory)
	scene.queue_free()
	await process_frame
	print("RIFT_GEM_XP: ", checks - failures, "/", checks)
	quit(1 if failures else 0)

# Controlled inventory only. The pilot has no natural legendary gem drop yet.
func _fixtures(rewards: Rewards) -> bool:
	var state := rewards.workshop.snapshot()
	state.shop.loose.append({"id":GEM, "kind":"legendary", "type":"coloso", "rank":0, "xp":12})
	state.shop.loose.append({"id":SECOND, "kind":"legendary", "type":"pulso", "rank":0, "xp":0})
	state.shop.loose.append({"id":"max", "kind":"legendary", "type":"corona", "rank":100, "xp":0})
	if not rewards.workshop.restore_state(state):
		return false
	var ctx := {"encounterId":"test", "rewardId":"helm", "source":"alijo", "encounterLevel":70,
		"difficultyIndex":3, "cls":rewards.inventory.character_class, "playerLevel":70}
	for seed in 512:
		var item := rewards.loot.generate(ctx, seed)
		if item.get("slot") != "casco" or item.naturalSockets == 0:
			continue
		if not rewards.inventory.add(item) or not rewards.inventory.equip(item.id):
			return false
		return not rewards.workshop.execute("insert", {"gemId":GEM, "itemId":item.id, "index":0}).is_empty()
	return false

func _exercise(scene) -> void:
	var rewards: Rewards = scene._rewards
	if not check(_fixtures(rewards), "canonical equipped gem and loose fixtures"):
		return
	if not check(scene._start_rift(true), "enter extreme rift from the hub"):
		return
	var pilot = scene._dungeon
	var run: Run = pilot._run
	check(not rewards.record_rift(run), "active run rejected")
	for wave in 50:
		if pilot.snapshot().state != "active":
			break
		for id in pilot._actors.keys():
			var actor = pilot._actors[id]
			actor.receive_hit(actor.health.maximum + actor.shield_remaining + 1)
		pilot.advance(0.1)
	if not check(run.result().get("won", false), "actual guardian defeated"):
		return
	var receipt: String = run.result().receiptId
	check(not rewards.claim_rift_gem_xp(receipt, GEM), "reward not yet received")
	scene._actor.global_position = pilot.exit_position()
	rewards.inventory.capacity = 0
	if not check(scene._return_dungeon(), "return with pending piece"):
		return
	check(rewards.activity_receipt(receipt).pendingItem and not rewards.claim_rift_gem_xp(receipt, GEM), "wait for pickup")
	check(rewards.pending_rift_gems().is_empty(), "pending item blocks even the selector")
	rewards.inventory.capacity = 60
	rewards.retry_pending()
	var workshop := rewards.workshop
	var before := workshop.snapshot()
	var pending := rewards.pending_rift_gems()
	if not check(pending.size() == 1, "extreme receipt is selectable"):
		return
	var claim: String = pending.keys()[0]
	var preview := rewards.quote_rift_gem(claim, GEM)
	if not check(preview.get("nextRank") == 1 and preview.get("nextXp") == 5, "preview uses 007E"):
		return
	var changed := preview.duplicate(true)
	changed.tier = 100
	check(not rewards.commit_rift_gem(changed) and workshop.snapshot() == before, "tampered preview rejected")
	var copy: Checkpoint = scene._checkpoint
	if not check(copy.save_character(rewards, HUB, scene._battle), "save unused XP"):
		return
	var snapshot := copy.load_latest(scene._battle)
	if not check(not snapshot.is_empty(), "reopen before choice"):
		return
	var resumed: Rewards = snapshot.rewards
	check(resumed.pending_rift_gems() == pending, "same pending choices after restart")
	check(resumed.commit_rift_gem(preview) and resumed.pending_rift_gems().is_empty(), "redeem after restart")
	check(not resumed.commit_rift_gem(preview) and workshop.snapshot() == before, "no replay or aliasing")
	for invalid in ["", "unknown", "training-ruby-0", "max"]:
		check(not rewards.claim_rift_gem_xp(receipt, invalid), "invalid gem " + invalid)
	check(not rewards.claim_rift_gem_xp(receipt + "/foreign", GEM), "unrecognized result")
	check(workshop.execute("riftXp", {"gemId":GEM, "tier":100}).is_empty(), "UI cannot mint XP")
	check(workshop.execute("star", {"itemId":rewards.inventory.equipment().casco.id}, "rift-xp/v2/foreign").is_empty(), "reserved receipt namespace")
	check(workshop.snapshot() == before, "all rejections atomic")
	var hp: float = rewards.preview().effective.health
	var xp: Dictionary = rewards.progression_authority().export_state()
	var listener := func():
		notifications += 1
		check(not rewards.claim_rift_gem_xp(receipt, SECOND), "nested claim rejected")
	workshop.changed.connect(listener)
	var credited := rewards.claim_rift_gem_xp(receipt, GEM)
	workshop.changed.disconnect(listener)
	if not check(credited and notifications == 1, "single grant and notification"):
		return
	var after := workshop.snapshot()
	var equipped_id: String = rewards.inventory.equipment().casco.id
	var helmets: Array = after.shop.items.filter(func(row): return row.original.id == equipped_id)
	if not check(helmets.size() == 1 and not helmets[0].sockets.is_empty(), "same equipped socket"):
		return
	var gem: Dictionary = helmets[0].sockets[0]
	check(gem.id == GEM and gem.rank == 1 and gem.xp == 5, "T1 gives 13 XP, 12 + 13 - 20 = 5")
	check(rewards.preview().effective.health > hp, "equipped preview cache invalidated")
	check(after.shop.rifts.size() == 1 and after.shop.receipts.size() == before.shop.receipts.size() + 1, "one claim")
	check(after.economy == before.economy and after.shop.wallet == before.shop.wallet and after.cube == before.cube, "currency and Cube unchanged")
	check(rewards.progression_authority().export_state() == xp, "no player XP")
	check(rewards.record_rift(run) and not rewards.claim_rift_gem_xp(receipt, SECOND) and workshop.snapshot() == after, "replay with different gem rejected")
	_more_runs(rewards, run.result().context)
	var wire := rewards.capture_verified()
	if not check(not wire.is_empty(), "capture completed claims"):
		return
	for field in ["receipts", "rifts"]:
		var damaged := wire.duplicate(true)
		damaged.workshop.shop[field].pop_back()
		check(not Rewards.new().restore_character(damaged, scene._battle, 42, 3), "reject missing " + field)
	var journal: Checkpoint = scene._checkpoint
	if not check(journal.save_character(rewards, HUB, scene._battle), "verified save"):
		return
	var loaded := journal.load_latest(scene._battle)
	if not check(not loaded.is_empty(), "restore"):
		return
	var restored: Rewards = loaded.rewards
	check(restored.workshop.snapshot() == workshop.snapshot(), "gems and both ledgers restored")
	check(not restored.claim_rift_gem_xp(receipt, SECOND), "old receipt not available in fresh expedition")
	completed = true

func _more_runs(rewards: Rewards, context: Dictionary) -> void:
	for mode in ["timeout", "normal", "tier100"]:
		var ctx := context.duplicate(true)
		ctx.runId = "test/" + mode
		if mode == "normal":
			ctx.activityType = "rift"
			ctx.tier = 0
		elif mode == "tier100":
			ctx.highestRift = 99
			ctx.tier = 100
		var run := Run.new()
		if not check(run.configure(ctx, Catalog.entry_quote(ctx).receiptId, 0), mode + " setup"):
			return
		if mode == "timeout":
			run.advance(Catalog.EXTREME_LIMIT_MS)
			check(not rewards.record_rift(run) and not rewards.claim_rift_gem_xp(run.result().receiptId, SECOND), "timeout denied")
			continue
		for i in 13:
			var id := "elite/" + str(i)
			if not run.register_spawn(id, "élite", false) or not run.record_defeat(id, i):
				check(false, "elite registration")
				return
		if not check(run.register_spawn("boss", "jefe", true) and run.record_defeat("boss", 14) and rewards.record_rift(run), mode + " complete"):
			return
		var receipt: String = run.result().receiptId
		if mode == "tier100":
			var workshop := rewards.workshop
			var helmet: String = rewards.inventory.equipment().casco.id
			if not check(rewards.inventory.unequip("casco") and workshop.bind_stash_access("test", func(): return true), "prepare stash"):
				return
			var quote := workshop.stash_quote(helmet, "bag", workshop.stash_snapshot().revision)
			if not check(workshop.stash_execute(quote), "store gemmed helmet"):
				return
			var snapshot := workshop.snapshot()
			check(not rewards.claim_rift_gem_xp(receipt, GEM) and workshop.snapshot() == snapshot, "stashed gem protected")
		var credited := rewards.claim_rift_gem_xp(receipt, SECOND)
		if mode == "normal":
			check(not credited, "normal tier zero has no 007E XP")
		else:
			var gem: Dictionary = rewards.workshop.snapshot().shop.loose.filter(func(g): return g.id == SECOND).front()
			check(credited and gem.rank == 5 and gem.xp == 17, "T100 grants 137 XP to loose gem with five rank ups")
	extra_runs_completed = true
