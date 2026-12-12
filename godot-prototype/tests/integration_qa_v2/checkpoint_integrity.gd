extends SceneTree
## Exercise semantic fallback with valid envelopes in disposable V2 journals.
const Checkpoint = preload("res://scripts/integration/world_v2_character_checkpoint.gd")
const Rewards = preload("res://scripts/integration/world_v2_rewards.gd")
const Battle = preload("res://scripts/integration/combat_bridge.gd")
const Balance = preload("res://scripts/progression/balance_bridge.gd")
const Progress = preload("res://scripts/progression/progression.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const HUB = "hub/act-0"

var battle := Battle.new()
var balance := Balance.new()
var checks := 0
var failures := 0

func check(ok: bool, label: String) -> bool:
	checks += 1
	if not ok:
		failures += 1
		push_error(label)
	return ok

func _initialize() -> void:
	if not check(battle.enable() and balance.enable(), "canonical cores required"):
		quit(1)
		return
	for index in Classes.IDS.size():
		var path := Checkpoint.TEST_PREFIX + Crypto.new().generate_random_bytes(8).hex_encode()
		var journal := Checkpoint.new(path)
		_roundtrip(journal, Classes.IDS[index], index % 4)
		for slot in 2:
			var file := journal._store._path(slot)
			if FileAccess.file_exists(file):
				DirAccess.remove_absolute(file)
		DirAccess.remove_absolute(path)
	print("CHECKPOINT_INTEGRITY: ", checks - failures, "/", checks)
	quit(1 if failures else 0)

func _roundtrip(journal: Checkpoint, cls: String, difficulty: int) -> void:
	var rewards := Rewards.new(1)
	var progress := Progress.new(balance.required)
	if not check(rewards.configure(progress, battle, cls, 1234, difficulty), cls + " configure"):
		return
	var boss := battle.encounter(1, difficulty, "jefe")
	var event := {"id":"boss/first", "archetype":"jefe", "activityId":"region", "level":1, "elite":false}
	if not check(rewards.record(event, boss, difficulty) and rewards.inventory.bag_count() == 1, cls + " reward"):
		return
	var item: Dictionary = rewards.inventory.bag()[0]
	if not check(not rewards.workshop.execute("star", {"itemId":item.id}, "smith/first").is_empty(), cls + " upgrade"):
		return
	check(rewards.workshop.set_favorite(item.id, true), cls + " protect instance")
	if not check(journal.save_character(rewards, HUB, battle), cls + " save"):
		return
	var first := journal.load_latest(battle)
	if not check(not first.is_empty(), cls + " read"):
		return
	var loaded: Rewards = first.rewards
	var state := rewards.workshop.snapshot()
	check(loaded.workshop.snapshot() == state and loaded.workshop.is_favorite(item.id), cls + " protected item and ledgers")
	check(loaded.workshop.execute("star", {"itemId":item.id}, "smith/first").is_empty() and loaded.workshop.snapshot() == state, cls + " replay inert")
	check(loaded.progression_authority().export_state() == progress.export_state(), cls + " xp and receipts")
	rewards.inventory.capacity = 1
	event.id = "boss/overflow"
	check(rewards.record(event, boss, difficulty) and rewards.inspection().pending == 1, cls + " full bag")
	check(not journal.save_character(rewards, HUB, battle) and journal.load_latest(battle).sequence == first.sequence, cls + " pending blocks overwrite")
	rewards.inventory.capacity = 60
	rewards.retry_pending()
	check(rewards.inventory.bag_count() == 2 and journal.save_character(rewards, HUB, battle), cls + " drain and save")
	if cls != Classes.DEFAULT:
		return
	var valid := journal.load_latest(battle)
	for field in ["gold", "dust", "metal", "essence", "shards", "receipts", "claims", "income", "rifts", "gemXp", "duplicate"]:
		var broken: Dictionary = valid.payload.duplicate(true)
		var ledger: Dictionary = broken.character.workshop
		match field:
			"gold": ledger.shop.wallet.erase("gold")
			"dust": ledger.shop.wallet.dust = null
			"metal", "essence", "shards": ledger.economy.stock.erase(field)
			"receipts": ledger.shop.erase("receipts")
			"claims": ledger.economy.claims.pop_back()
			"income": ledger.economy.receipts.pop_back()
			"rifts": ledger.shop.erase("rifts")
			"gemXp": ledger.shop.loose.front().erase("xp")
			"duplicate": ledger.economy.receipts.append(ledger.economy.receipts.front())
		if not check(journal._store.save(broken, valid.slot), "fixture " + field):
			return
		var restored := journal.load_latest(battle)
		check(restored.get("sequence") == valid.sequence and restored.rewards.workshop.snapshot() == rewards.workshop.snapshot(), "fallback " + field)
	check(journal.save_character(rewards, HUB, battle), "repair alternate slot")
	var incomplete: Dictionary = valid.payload.duplicate(true)
	incomplete.character.workshop.shop.wallet.erase("gold")
	check(journal._store.save(incomplete) and journal._store.save(incomplete), "two incomplete slots")
	var before := journal._store.candidates()
	check(journal.load_latest(battle).is_empty(), "no candidate when both slots are incomplete")
	check(not journal.save_character(rewards, HUB, battle) and journal._store.candidates() == before, "preserve both damaged records")
