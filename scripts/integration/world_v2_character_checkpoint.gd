extends RefCounted
## Isolated two-slot journal for a CHARACTER starting a NEW expedition.
## Not a legacy profile, full world snapshot or an anti-cheat mechanism.
const Store=preload("res://scripts/character/profile_store.gd")
const Rewards=preload("res://scripts/integration/world_v2_rewards.gd")
const Rules=preload("res://scripts/activities/activity_rules.gd")
const World=preload("res://scripts/world_v2/world_catalog.gd")
const Regions=preload("res://scripts/region_core/region_catalog.gd")
const FORMAT:="edran-v2-character-expedition-1"
const DIRECTORY:="user://edran-world-v2-character"
const TEST_PREFIX:="user://edran-v2-checkpoint-test-"
var _store:=Store.new()
var _valid_directory:=false

func _init(directory:String=DIRECTORY)->void:
	_valid_directory=directory==DIRECTORY
	if directory.begins_with(TEST_PREFIX):
		var suffix:=directory.trim_prefix(TEST_PREFIX)
		_valid_directory=suffix.length()==16 and suffix.is_valid_hex_number(false)
	if _valid_directory:_store.directory=directory

# Only inspect a profile after reconstruct has validated types and uniqueness.
# Creation defaults in 007E/F are unsafe for a persisted V2 ledger: a missing
# balance must trigger fallback instead of silently resetting it to zero.
static func _complete_ledger(workshop: Dictionary) -> bool:
	var shop: Dictionary = workshop.shop
	var economy: Dictionary = workshop.economy
	if not shop.has_all(["receipts", "rifts"]):
		return false
	for currency in ["gold", "dust", "weapon", "armor", "jewelry", "universal"]:
		if shop.wallet.get(currency) == null:
			return false
	for material in ["metal", "essence", "shards"]:
		if economy.stock.get(material) == null:
			return false
	for gem in shop.loose:
		if not gem.has("xp"):
			return false
	for item in shop.items:
		for gem in item.sockets:
			if gem != null and not gem.has("xp"):
				return false
	# credit_encounter writes both sides in the same transaction.
	var unmatched := {}
	for claim in economy.claims:
		unmatched["income/" + claim] = true
	for receipt in economy.receipts:
		if receipt.begins_with("income/") and not unmatched.erase(receipt):
			return false
	return unmatched.is_empty()

func _prepare(payload:Dictionary,battle)->Dictionary:
	if not Rules.shape(payload,["schema","mode","hubId","seed","difficulty","character"]):return {}
	if payload.schema!=FORMAT or payload.mode!="new-expedition" or not payload.hubId is String or not payload.character is Dictionary:return {}
	if not Rules.integer(payload.seed,0,Rules.MAX_SEED,true) or not Rules.integer(payload.difficulty,0,3,true):return {}
	var hub:=World.get_hub(payload.hubId)
	if hub.is_empty():return {}
	var entry:=Regions.get_region(hub.entryZone)
	if entry.is_empty():return {}
	var rewards:=Rewards.new()
	if not rewards.restore_character(payload.character,battle,int(payload.seed),int(payload.difficulty)):return {}
	if not _complete_ledger(payload.character.workshop):return {}
	if rewards.inventory.level<int(entry.minLevel):return {}
	return {"payload":payload.duplicate(true),"hubId":payload.hubId,"seed":int(payload.seed),"difficulty":int(payload.difficulty),"rewards":rewards}

func load_latest(battle)->Dictionary:
	if not _valid_directory or not battle.ready():return {}
	for row in _store.candidates():
		var prepared:=_prepare(row.profile,battle)
		if prepared.is_empty():continue
		prepared["slot"]=row.slot
		prepared["sequence"]=row.sequence
		return prepared
	return {}

func has_files()->bool:return _valid_directory and _store.has_files()

func save_character(rewards:Rewards,hub_id:String,battle)->bool:
	if not _valid_directory or not is_instance_valid(rewards) or not battle.ready():return false
	var context:=rewards.checkpoint_context()
	if context.is_empty():return false
	var profile:=rewards.capture_verified()
	if profile.is_empty():return false
	var payload:Dictionary={"schema":FORMAT,"mode":"new-expedition","hubId":hub_id,"seed":context.seed,"difficulty":context.difficulty,"character":profile}
	if _prepare(payload,battle).is_empty():return false
	var prior:=load_latest(battle)
	# Never erase the only potentially recoverable data just because semantic
	# validation now fails. A deliberate migration/recovery must be separate.
	if prior.is_empty() and has_files():return false
	var preserve:int=prior.get("slot",-1)
	if not _store.save(payload,preserve):return false
	var after:=load_latest(battle)
	if after.is_empty() or after.sequence<=prior.get("sequence",0) or after.hubId!=hub_id or after.seed!=context.seed or after.difficulty!=context.difficulty:return false
	# JSON numbers normalize to floats. Compare the canonical reconstructed
	# authorities, not the raw variant types of the serialized envelope.
	var loaded:Rewards=after.rewards
	var verified:=loaded.capture_verified()
	if verified.is_empty() or verified.get("favoriteIds", []) != profile.get("favoriteIds", []):return false
	return loaded.inventory.export_state()==rewards.inventory.export_state() and loaded.progression_authority().export_state()==rewards.progression_authority().export_state() and loaded.workshop.snapshot()==rewards.workshop.snapshot() and verified.skillLoadout==profile.skillLoadout and verified.paragon==profile.paragon and verified.passiveAtlas==profile.passiveAtlas
