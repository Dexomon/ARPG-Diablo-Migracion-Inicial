extends RefCounted
## Single session owner of the workshop; never modifies canonical item dictionaries.
signal changed
const Resonance = preload("res://scripts/integration/resonance_bridge.gd")
const CUBE_COMMANDS := ["extract","ascend","transmute","distill","assign","clear"]
const GemBridge = preload("res://scripts/integration/gem_bridge.gd")
const Trade = preload("res://scripts/merchant_core/trade.gd")
const StashRules=preload("res://scripts/stash_core/stash_rules.gd")
var _stash_character: String=""
var _stash_contact:Callable
const LootBridge = preload("res://scripts/integration/loot_bridge.gd")
const MERCHANT_STOCK_LIMIT := 21
const MERCHANT_PER_SLOT := 3
const MERCHANT_BUYBACK_LIMIT := 24
const MERCHANT_QUOTE_MS := 600000
const Assortment = preload("res://scripts/merchant_core/assortment.gd")
var _merchant_character := ""
var _merchant_id := ""
var _stalls := {}
var _merchant_revision := 0
var _merchant_expiry := 0
var _merchant_stock := {}
var _merchant_buyback := {}
var _merchant_pending_receipt := ""
const ECON := "res://loot/economy_api.gd"
const GEMS := "res://loot/gems_api.gd"
const RiftAwards = preload("res://scripts/loot_progression_v2/rift_awards.gd")
const GemDrops = preload("res://scripts/loot_progression_v2/gem_drops.gd")
const RIFT_XP_PREFIX := "rift-xp/"
const GEM_COMMANDS := ["add", "insert", "remove", "combine"]
const ECON_COMMANDS := ["star", "enchant", "reforge", "fabricate", "salvage"]
var _gems: Script
var _econ: Script
var _preview = GemBridge.new()
var _inventory
var _shop := {}
var _economy := {}
var _resonance = Resonance.new()
var _cube := {}
var _run_id: String
var _sequence := 0
var _busy := false
# The evaluator depends on class/level/rank, equipped instances and their
# wrappers/history, cube assignment, contextual flags, Paragon and Atlas.
# Wallet-only income, XP within one level and unequipped pickup cannot change it.
const PREVIEW_CACHE_LIMIT := 16
var _preview_cache: Array[Dictionary]=[]
var _preview_hits:=0
var _preview_misses:=0
var _preview_last_usec:=0
var _preview_peak_usec:=0

func _invalidate_preview() -> void:
	_preview_cache.clear()

func preview_diagnostics() -> Dictionary:
	return {"hits":_preview_hits,"misses":_preview_misses,"entries":_preview_cache.size(),"lastUsec":_preview_last_usec,"peakUsec":_preview_peak_usec}

const FAVORITE_BLOCKED := ["salvage","extract","ascend","transmute","reforge","sell"]
var _favorite_ids: Dictionary={}

var difficulty: int = 0

func enable(inventory, equipment_stats, run_id: String) -> bool:
	if ready() or inventory.mode() != "loot2" or run_id.is_empty():
		return false
	if not ResourceLoader.exists(ECON) or not ResourceLoader.exists(GEMS) or not _preview.enable(equipment_stats):
		return false
	var econ = load(ECON)
	var gems = load(GEMS)
	if not econ is Script or not gems is Script:
		return false
	for method in ["create_economy", "verify_economy", "economy_quote", "economy_transact", "history_for", "contribution_patch", "materialize"]:
		if not GemBridge._has_method(econ, method):
			return false
	_gems = gems
	_econ = econ
	_inventory = inventory
	_run_id = run_id
	var loose: Array = []
	for i in 3:
		loose.append({"id":"training-ruby-%d" % i,"type":"rubi","kind":"ordinary","rank":1,"xp":0})
	loose.append({"id":"training-sapphire","type":"zafiro","kind":"ordinary","rank":1,"xp":0})
	_shop = _gems.workshop({"items":[],"loose":loose,"wallet":{"gold":30000,"dust":20}})
	_economy = _econ.create_economy({"metal":30,"essence":15,"shards":8})
	if _resonance.enable(): _cube = _resonance.create()
	if _shop.is_empty() or _economy.is_empty() or not _sync_owned():
		_shop = {}
		_economy = {}
		return false
	_inventory.bind_equipment_validator(_valid_equipment)
	_inventory.bind_ownership_validator(_validate_pickup)
	_inventory.bind_details_provider(_describe_identity)
	_inventory.changed.connect(_on_inventory_changed)
	return true

func ready() -> bool:
	return not _shop.is_empty() and not _economy.is_empty()

func wallet_gold() -> int:
	return int(_shop.wallet.gold) if ready() else 0

func snapshot() -> Dictionary:
	if not ready(): return {}
	var result := {"shop":_shop.duplicate(true),"economy":_economy.duplicate(true)}
	if cube_ready(): result.cube = _cube.duplicate(true)
	return result

func cube_ready() -> bool:
	return _resonance.ready() and not _cube.is_empty()

func cube_catalog() -> Array:
	return _resonance.catalog(_cube) if cube_ready() else []

func cube_unlocked() -> bool:
	return cube_ready() and _inventory.level == 70 and difficulty >= 3

func identity(original: Dictionary) -> Dictionary:
	return _resonance.identity(original) if cube_ready() else {}

func _describe_identity(original: Dictionary) -> String:
	var meta := identity(original)
	if meta.is_empty(): return ""
	if meta.unique != null:
		return "Poder: %s · %s %.3f · %d puntos" % [meta.unique.name,meta.unique.stat,meta.unique.value,meta.unique.cost]
	if meta.set != null: return "Conjunto: " + meta.set.name
	return "Sin identidad de resonancia"

func _validate_pickup(original: Dictionary) -> bool:
	return not cube_ready() or original.id not in _cube.consumed

func _cube_request() -> Dictionary:
	var equipped := _equipped_ids()
	return {"shop":_shop,"economy":_economy,"cube":_cube,"context":_context(),
		"equipped":equipped,"capacity":_inventory.capacity+equipped.size()+_inventory.stash_count()}

func _context() -> Dictionary:
	return {"encounterId":_run_id,"rewardId":"craft-context","source":"alijo","encounterLevel":_inventory.level,
		"difficultyIndex":difficulty,"cls":_inventory.character_class,"playerLevel":_inventory.level,"unlockedTorment":0,"highestRift":0}

func _equipped_ids() -> Array:
	return _inventory.equipment().values().map(func(item): return item.id)

func _sync_owned() -> bool:
	var originals: Array = _inventory.bag()
	originals.append_array(_inventory.equipment().values())
	originals.append_array(_inventory.stash())
	var existing := {}
	for item in _shop.items:
		existing[item.original.id] = item
	var next := _shop.duplicate(true)
	next.items = []
	for original in originals:
		var wrapper: Dictionary = existing.get(original.id, {})
		if wrapper.is_empty():
			wrapper = _gems.socketed_item(original)
		if wrapper.is_empty() or wrapper.original != original:
			return false
		next.items.append(wrapper)
	# Unexpected ownership deletion must not silently lose a gem or history.
	for old in existing:
		if not _inventory.owns(old):
			return false
	next = _gems.workshop(next)
	if next.is_empty() or _econ.verify_economy(_economy, next).is_empty() or (cube_ready() and _resonance.verify(_cube,next,_economy).is_empty()):
		return false
	_shop = next
	return true

# The canonical gems API checks cross-slot legendary count/type and class/level.
# Validate before inventory equip or shop commit; never retain stale combat stats.
func _valid_equipment(equipment: Dictionary) -> bool:
	return _validate_equipment(equipment,_shop)

func _validate_equipment(equipment: Dictionary, shop: Dictionary) -> bool:
	var wanted := {}
	for original in equipment.values(): wanted[original.id] = original
	var wrappers: Array = []
	for item in shop.items:
		if wanted.has(item.original.id):
			if wanted[item.original.id] != item.original: return false
			wrappers.append(item)
	if wrappers.size() != wanted.size(): return false
	return not _gems.contributions(wrappers,_inventory.character_class,_inventory.level,{}).is_empty()

func _on_inventory_changed() -> void:
	if _busy:
		return
	if not _sync_owned():
		push_error("Workshop ownership mismatch")
		return
	changed.emit()

## Exact instance IDs, not base IDs or mutable item labels.
func favorite_ids() -> Array:
	var ids:=_favorite_ids.keys()
	ids.sort()
	return ids

func is_favorite(id: String) -> bool:
	return _favorite_ids.has(id)

func set_favorite(id: String, marked: bool) -> bool:
	if not ready() or _busy or not _inventory.owns(id) or is_favorite(id)==marked: return false
	if marked: _favorite_ids[id]=true
	else: _favorite_ids.erase(id)
	# A quote issued before protection changed cannot be reused.
	_merchant_revision+=1
	_merchant_pending_receipt=""
	changed.emit()
	return true

# Used only on a new workshop during semantic profile reconstruction.
# Reject the entire candidate rather than silently dropping invalid IDs.
func restore_favorites(ids: Variant) -> bool:
	if not ready() or _busy or not _favorite_ids.is_empty() or not ids is Array or ids.size()>247: return false
	var checked: Dictionary={}
	for id in ids:
		if not id is String or id.is_empty() or checked.has(id) or not _inventory.owns(id): return false
		checked[id]=true
	_favorite_ids=checked
	return true

func _favorite_command_blocked(type: String, fields: Dictionary) -> bool:
	return type in FAVORITE_BLOCKED and fields.get("itemId") is String and is_favorite(fields.itemId)

func _keeps_favorites(shop: Dictionary) -> bool:
	if _favorite_ids.is_empty(): return true
	var owned: Dictionary={}
	for wrapper in shop.items: owned[wrapper.original.id]=true
	for id in _favorite_ids:
		if not owned.has(id): return false
	return true

func _gem_bag_full(type: String) -> bool:
	return type == "remove" and _run_id.begins_with("v2-pilot/") and _shop.loose.size() >= GemDrops.CAPACITY

func quote(type: String, fields: Dictionary = {}) -> Dictionary:
	if not ready() or _gem_bag_full(type) or _favorite_command_blocked(type,fields) or _stored_command_blocked(fields):
		return {}
	var cmd := fields.duplicate(true)
	cmd.type = type
	if type in CUBE_COMMANDS:
		return _resonance.quote(_cube_request(),cmd) if cube_ready() else {}
	if type in ECON_COMMANDS:
		return _econ.economy_quote(_economy, _shop, cmd, _context())
	if type in ["insert","remove","combine"]:
		# The gems core is pure: validate an isolated candidate, never commit
		# its preview receipt or generated gem into the live workshop.
		cmd.id="preview-gem/"+Crypto.new().generate_random_bytes(12).hex_encode()
		var preview:Dictionary=_gems.transact(_shop,cmd)
		if preview.is_empty() or not _validate_equipment(_inventory.equipment(),preview.state):return {}
		var checked:Dictionary=_econ.verify_economy(_economy,preview.state)
		if checked.is_empty() or (cube_ready() and _resonance.verify(_cube,preview.state,checked).is_empty()):return {}
		return {"cost":preview.cost.duplicate(true)}
	if type == "add":
		for item in _shop.items:
			if item.original.id == cmd.get("itemId"):
				var cost: Dictionary = _gems.socket_quote(item, cmd.get("method","materials"), cmd.get("catalyst","universal"))
				return {} if cost.is_empty() else {"cost":cost}
	return {}

# UI cannot grant income/rift XP or pick its own seed. Stable explicit ID is
# accepted for retry/automation; one namespace across both core receipt ledgers.
func execute(type: String, fields: Dictionary = {}, receipt: String = "") -> Dictionary:
	if not ready() or _busy or _gem_bag_full(type) or _favorite_command_blocked(type,fields) or _stored_command_blocked(fields) or (type not in GEM_COMMANDS and type not in ECON_COMMANDS and type not in CUBE_COMMANDS):
		return {}
	if receipt.is_empty():
		_sequence += 1
		receipt = "workshop/%s/%d" % [_run_id, _sequence]
	if receipt.begins_with(RiftAwards.PREFIX) or receipt.begins_with(RIFT_XP_PREFIX + "v2/") or receipt in _shop.receipts or receipt in _economy.receipts:
		return {}
	var cmd := fields.duplicate(true)
	cmd.id = receipt
	cmd.type = type
	if type in ["fabricate","reforge","ascend","transmute"]:
		cmd.seed = randi()
	var next_shop: Dictionary
	var next_economy: Dictionary = _economy
	var next_cube: Dictionary = _cube
	var result: Dictionary
	if type in CUBE_COMMANDS:
		if not cube_ready(): return {}
		result = _resonance.transact(_cube_request(),cmd)
		if result.is_empty(): return {}
		next_shop = result.shop
		next_economy = result.economy
		next_cube = result.cube
	elif type in GEM_COMMANDS:
		result = _gems.transact(_shop, cmd)
		if result.is_empty(): return {}
		next_shop = result.state
	else:
		var equipped := _equipped_ids()
		result = _econ.economy_transact({"shop":_shop,"economy":_economy,"context":_context(),
			"equipped":equipped,"capacity":_inventory.capacity+equipped.size()+_inventory.stash_count()}, cmd)
		if result.is_empty(): return {}
		next_shop = result.shop
		next_economy = result.economy
	next_shop = _gems.workshop(next_shop)
	if next_shop.is_empty() or not _keeps_favorites(next_shop): return {}
	next_economy = _econ.verify_economy(next_economy, next_shop)
	if next_economy.is_empty() or not _validate_equipment(_inventory.equipment(),next_shop): return {}
	if cube_ready():
		next_cube = _resonance.verify(next_cube,next_shop,next_economy)
		if next_cube.is_empty(): return {}
	var originals: Array = next_shop.items.map(func(item): return item.original)
	_busy = true
	if not _inventory.apply_workshop_owned(originals, false):
		_busy = false
		return {}
	_shop = next_shop
	_economy = next_economy
	_cube = next_cube
	_invalidate_preview()
	_inventory.changed.emit()
	changed.emit()
	_busy = false
	return {"receipt":receipt,"cost":result.get("cost",{}).duplicate(true),"gain":result.get("gain",{}).duplicate(true),"output":result.get("output",null)}

func inspect(item_id: String) -> Dictionary:
	if not ready(): return {}
	for item in _shop.items:
		if item.original.id == item_id:
			var result: Dictionary = _econ.materialize(item, _econ.history_for(_economy, item_id))
			if not result.is_empty() and cube_ready(): result.identity = identity(item.original)
			return result
	return {}

func preview(cls: String, state: Dictionary, conditions: Dictionary = {}, paragon: Dictionary = {}, atlas_sources: Array = []) -> Dictionary:
	if not ready() or not state.get("level") is int or not state.get("paragonRank") is int: return {}
	var started:=Time.get_ticks_usec()
	var equipment: Dictionary=_inventory.equipment()
	var key: Dictionary={"cls":cls,"level":state.level,"rank":state.paragonRank,"equipment":equipment,"conditions":conditions,"paragon":paragon,"atlas":atlas_sources}
	for i in range(_preview_cache.size()-1,-1,-1):
		if _preview_cache[i].key==key:
			var row: Dictionary=_preview_cache.pop_at(i)
			_preview_cache.append(row)
			_preview_hits+=1
			var cached: Dictionary=row.value.duplicate(true)
			_preview_last_usec=Time.get_ticks_usec()-started
			_preview_peak_usec=maxi(_preview_peak_usec,_preview_last_usec)
			return cached
	_preview_misses+=1
	var result:=_preview_loadout(cls,state,equipment,conditions,paragon,atlas_sources)
	if not result.is_empty():
		if _preview_cache.size()>=PREVIEW_CACHE_LIMIT: _preview_cache.pop_front()
		_preview_cache.append({"key":key.duplicate(true),"value":result.duplicate(true)})
	_preview_last_usec=Time.get_ticks_usec()-started
	_preview_peak_usec=maxi(_preview_peak_usec,_preview_last_usec)
	return result

# Read-only equipment comparison. Resolve the same verified wrappers, stars, gems,
# sets and cube as the live calculation. Never equip or transact for a preview.
func preview_replacement(item_id: String, cls: String, state: Dictionary, conditions: Dictionary = {}, paragon: Dictionary = {}, atlas_sources: Array = []) -> Dictionary:
	if not ready() or cls != _inventory.character_class or state.get("level") != _inventory.level: return {}
	var chosen := {}
	for item in _inventory.bag():
		if item.id == item_id:
			chosen = item
			break
	if chosen.is_empty(): return {}
	var equipment: Dictionary = _inventory.equipment()
	equipment[chosen.slot] = chosen
	if not _validate_equipment(equipment,_shop): return {}
	return _preview_loadout(cls,state,equipment,conditions,paragon,atlas_sources)

func _preview_loadout(cls: String, state: Dictionary, equipment: Dictionary, conditions: Dictionary, paragon: Dictionary, atlas_sources: Array = [], extra_wrapper:Dictionary={}) -> Dictionary:
	if not ready(): return {}
	var wanted := {}
	for original in equipment.values(): wanted[original.id] = original
	var wrapped := {}
	var patches := {}
	var candidates:Array=_shop.items if extra_wrapper.is_empty() else _shop.items+[extra_wrapper]
	for item in candidates:
		if not wanted.has(item.original.id): continue
		if wanted[item.original.id] != item.original: return {}
		wrapped[item.original.slot] = item
		var patch: Dictionary = _econ.contribution_patch(item, _econ.history_for(_economy, item.original.id))
		if patch.is_empty(): return {}
		patches[item.original.id] = patch
	if wrapped.size() != equipment.size(): return {}
	var resonance := {}
	var resonance_sources: Array = []
	var gem_conditions: Dictionary = conditions
	if cube_ready():
		resonance = _resonance.resolve(cls,state.level,wrapped.values(),_cube,conditions)
		if resonance.is_empty(): return {}
		resonance_sources = resonance.modifiers
		gem_conditions = Resonance.gem_flags(conditions)
	var result: Dictionary = _preview.evaluate(cls, state, wrapped, gem_conditions, patches, paragon,resonance_sources,atlas_sources)
	if not result.is_empty() and cube_ready(): result.resonance = resonance
	if not result.is_empty():
		result.mode = "balance_workshop_preview"
	return result

func enchant_options(item_id: String) -> Array:
	var current := inspect(item_id)
	if current.is_empty(): return []
	var catalog: Script = load("res://loot/catalog.gd")
	var options: Array = catalog.get_script_constant_map().get("AFFIXES", {}).get(current.piece.slot, []).duplicate()
	for affix in current.piece.affixes:
		options.erase(affix.stat)
	return options

# Arena owns the encounter event and supplies its frozen context. No UI access
# through execute(); transaction IDs share the existing receipt namespace.
func credit_encounter(context: Dictionary, claim_id: String, gem_seed: int = -1, rift_tier: int = 0) -> Dictionary:
	if rift_tier != 0 and (gem_seed < 0 or context.get("source") != "fisura-extrema" or not claim_id.begins_with("v2/")):
		return {}
	if gem_seed < -1 or gem_seed > 0xffffffff: return {}
	if not ready() or _busy or claim_id.is_empty(): return {}
	if context.get("cls") != _inventory.character_class or context.get("playerLevel") != _inventory.level: return {}
	var receipt := "income/" + claim_id
	if receipt in _shop.receipts or receipt in _economy.receipts: return {}
	var result: Dictionary = _econ.economy_transact({"shop":_shop,"economy":_economy,"context":context,
		"equipped":_equipped_ids(),"capacity":_inventory.capacity+_equipped_ids().size()+_inventory.stash_count()},
		{"id":receipt,"type":"income","claimId":claim_id})
	if result.is_empty(): return {}
	if gem_seed >= 0:
		var drops := GemDrops.roll(result.shop, context, gem_seed, claim_id)
		if rift_tier != 0 and not RiftAwards.issue(result.shop, result.economy, claim_id, rift_tier):
			return {}
		if not drops.is_empty() or rift_tier != 0:
			result.shop.loose.append_array(drops)
			result.shop = _gems.workshop(result.shop)
			if result.shop.is_empty(): return {}
	if cube_ready() and _resonance.verify(_cube,result.shop,result.economy).is_empty(): return {}
	_shop = result.shop
	_economy = result.economy
	_busy = true
	changed.emit()
	_busy = false
	return result.gain.duplicate(true)

func _earned_rifts() -> Dictionary:
	if not ready(): return {}
	return RiftAwards.pending(_shop, _economy).get("tiers", {})

# Preview and commit use the exact same pure 007E transaction.
func _rift_gem_candidate(claim: String, gem_id: String) -> Dictionary:
	if _busy or not ready() or _inventory.level != 70 or gem_id.is_empty():
		return {}
	var tier: int = _earned_rifts().get(claim, 0)
	if tier == 0:
		return {}
	for wrapper in _shop.items:
		if _inventory.is_stashed(wrapper.original.id):
			for gem in wrapper.sockets:
				if gem != null and gem.id == gem_id:
					return {}
	var receipt := RIFT_XP_PREFIX + claim
	if receipt in _economy.receipts:
		return {}
	var outcome: Dictionary = _gems.transact(_shop, {
		"type":"riftXp", "id":receipt, "riftId":claim,
		"tier":tier, "inTime":true, "gemId":gem_id
	})
	if outcome.is_empty():
		return {}
	var candidate: Dictionary = outcome.state
	if not _validate_equipment(_inventory.equipment(), candidate):
		return {}
	if _econ.verify_economy(_economy, candidate).is_empty():
		return {}
	if cube_ready() and _resonance.verify(_cube, candidate, _economy).is_empty():
		return {}
	var original := RiftAwards.find_gem(_shop, gem_id)
	var improved := RiftAwards.find_gem(candidate, gem_id)
	var quote := {"claim":claim, "tier":tier, "gemId":gem_id, "type":original.type,
		"rank":original.rank, "xp":original.xp, "nextRank":improved.rank, "nextXp":improved.xp}
	return {"shop":candidate, "quote":quote}

func _credit_rift_gem(quote: Dictionary) -> bool:
	if not quote.get("claim") is String or not quote.get("gemId") is String:
		return false
	var candidate := _rift_gem_candidate(quote.claim, quote.gemId)
	if candidate.is_empty() or candidate.quote != quote:
		return false
	_busy = true
	_shop = candidate.shop
	_invalidate_preview()
	changed.emit()
	_busy = false
	return true

# On a fresh authority, the restored wrapper IDs must be exactly the inventory's
# owned IDs. Both ledgers and every gem/affix history are validated together.
func restore_state(input: Dictionary) -> bool:
	if not ready() or _busy or not _shop.receipts.is_empty() or not _economy.receipts.is_empty(): return false
	if not input.get("shop") is Dictionary or not input.get("economy") is Dictionary: return false
	var next_shop: Dictionary = _gems.workshop(input.shop)
	if next_shop.is_empty(): return false
	var next_economy: Dictionary = _econ.verify_economy(input.economy,next_shop)
	if next_economy.is_empty() or not _validate_equipment(_inventory.equipment(),next_shop): return false
	for id in next_shop.receipts:
		if id in next_economy.receipts: return false
	var expected := {}
	for item in _shop.items: expected[item.original.id] = item.original
	if next_shop.items.size() != expected.size(): return false
	for item in next_shop.items:
		if not expected.has(item.original.id) or expected[item.original.id] != item.original: return false
	var next_cube := _cube
	if input.has("cube"):
		if not cube_ready() or not input.cube is Dictionary: return false
		next_cube = _resonance.verify(input.cube,next_shop,next_economy)
		if next_cube.is_empty(): return false
	_shop = next_shop
	_economy = next_economy
	_cube = next_cube
	_invalidate_preview()
	return true

## Merchant pilot — authority is this workshop, not the panel. Stock and
## buyback are session-only; wallet, canonical ownership and receipt ledgers
## use the existing profile format. No selling modified/rare/identity gear.
func _merchant_pristine(wrapper: Dictionary) -> bool:
	if wrapper.is_empty() or int(wrapper.get("added",0))!=0 or wrapper.sockets.any(func(g): return g!=null): return false
	var item: Dictionary=wrapper.original
	if item.rarity not in ["común","poco común"] or not _econ.history_for(_economy,item.id).is_empty(): return false
	var meta:=identity(item)
	return meta.get("unique")==null and meta.get("set")==null

func _merchant_price(wrapper: Dictionary, action: String) -> int:
	var quote: Dictionary=_econ.salvage_quote(wrapper)
	if quote.is_empty(): return 0
	var sell_price:=maxi(1,int(quote.gold))
	return 150+6*sell_price if action=="buy" else sell_price

func _merchant_start(character: String, vendor: String) -> bool:
	if not ready() or _busy or character.strip_edges().is_empty() or not Assortment.SLOTS.has(vendor): return false
	if not _merchant_character.is_empty() and _merchant_character != character: return false
	# Keep depleted stock and returns per seller. Only new levels renew offers.
	var stall: Dictionary = _stalls.get(vendor,{})
	if stall.get("level") != _inventory.level:
		var fresh := _generate_stock(vendor)
		if fresh.is_empty(): return false
		stall = {"level":_inventory.level,"stock":fresh,"returns":stall.get("returns",{})}
		_stalls[vendor] = stall
	_merchant_character = character
	_merchant_id = vendor
	_merchant_stock = stall.stock
	_merchant_buyback = stall.returns
	return true

func _generate_stock(vendor: String) -> Dictionary:
	var loot:=LootBridge.new()
	if not loot.enable(): return {}
	var token:=Crypto.new().generate_random_bytes(16).hex_encode()
	var seed:=randi()
	var stock: Dictionary={}
	var counts:Dictionary={}
	var target := mini(MERCHANT_STOCK_LIMIT, Assortment.SLOTS[vendor].size()*MERCHANT_PER_SLOT)
	for i in range(512):
		var ctx:=_context().merged({"rewardId":"merchant-stock/"+token+"/"+str(i),"source":"normal"},true)
		var piece:=loot.generate(ctx,seed,i)
		if piece.is_empty() or int(counts.get(piece.slot,0)) >= MERCHANT_PER_SLOT: continue
		if not Assortment.accepts(vendor,piece) or _inventory.owns(piece.id) or stock.has(piece.id): continue
		if not loot.can_equip(piece,_inventory.character_class,_inventory.level): continue
		var wrapper: Dictionary=_gems.socketed_item(piece)
		if not _merchant_pristine(wrapper): continue
		stock[piece.id]=wrapper
		counts[piece.slot]=int(counts.get(piece.slot,0))+1
		if stock.size()>=target: break
	return stock

func _merchant_offer(wrapper: Dictionary, action: String, protected: bool) -> Dictionary:
	var item: Dictionary=wrapper.original
	var label: String=_inventory.label_for(item)
	if item.slot == "botas" and Assortment.armored(item):
		label += " · Blindadas"
	return {"id":action+":"+item.id,"itemId":item.id,"action":action,"name":label,"slot":item.slot,"rarity":item.rarity,
		"description":_inventory.details_for(item)+("\nPieza protegida: no se puede vender en este piloto." if protected else ""),
		"price":_merchant_price(wrapper,action),"stock":1,"expiresAt":_merchant_expiry,"protected":protected}

func _merchant_model() -> Dictionary:
	if not ready() or _merchant_character.is_empty(): return {}
	var offers: Array=[]
	for wrapper in _merchant_stock.values():
		if not _inventory.owns(wrapper.original.id): offers.append(_merchant_offer(wrapper,"buy",false))
	for wrapper in _merchant_buyback.values():
		if not _inventory.owns(wrapper.original.id): offers.append(_merchant_offer(wrapper,"buyback",false))
	var equipped:=_equipped_ids()
	for wrapper in _shop.items:
		if wrapper.original.id in equipped or _inventory.is_stashed(wrapper.original.id): continue
		offers.append(_merchant_offer(wrapper,"sell",is_favorite(wrapper.original.id) or not _merchant_pristine(wrapper) or _merchant_buyback.size()>=MERCHANT_BUYBACK_LIMIT))
	var receipts: Array=[]
	for receipt in _economy.receipts:
		if str(receipt).begins_with("merchant/"): receipts.append(receipt)
	return {"characterId":_merchant_character,"merchantId":_merchant_id,"currency":"Oro","revision":_merchant_revision,
		"balance":wallet_gold(),"freeSlots":maxi(0,_inventory.capacity-_inventory.bag_count()),
		"fixture":false,"receipts":receipts,"offers":offers}

func merchant_snapshot(character: String, now: int, vendor: String = "mercader") -> Dictionary:
	if now<0 or not _merchant_start(character,vendor): return {}
	_merchant_revision+=1
	_merchant_expiry=now+MERCHANT_QUOTE_MS
	_merchant_pending_receipt=""
	return _merchant_model()

func merchant_receipt() -> String:
	if not ready() or _busy or _merchant_character.is_empty(): return ""
	_merchant_pending_receipt="merchant/"+Crypto.new().generate_random_bytes(16).hex_encode()
	return _merchant_pending_receipt

func merchant_execute(character: String, request: Dictionary, now: int) -> Dictionary:
	if not ready() or _busy or character!=_merchant_character or character.is_empty() or now<0: return {}
	if request.size()!=2 or not request.get("receipt") is String or not request.get("quote") is Dictionary: return {}
	var receipt: String=request.receipt
	if receipt.is_empty() or receipt!=_merchant_pending_receipt: return {}
	# One-use server-side intent, including on rejection. No receipt replay.
	_merchant_pending_receipt=""
	if receipt in _shop.receipts or receipt in _economy.receipts: return {}
	var model:=_merchant_model()
	var validated:=Trade.intent(model,request.quote,now,receipt)
	if validated.is_empty() or validated!=request or validated.quote.fixture: return {}
	var quote: Dictionary=validated.quote
	var id: String=quote.itemId
	var action: String=quote.action
	var next_shop:=_shop.duplicate(true)
	var next_economy:=_economy.duplicate(true)
	var next_stock:=_merchant_stock.duplicate(true)
	var next_buyback:=_merchant_buyback.duplicate(true)
	var wrapper: Dictionary={}
	if action=="sell":
		if is_favorite(id) or _inventory.is_stashed(id) or id in _equipped_ids() or next_buyback.size()>=MERCHANT_BUYBACK_LIMIT: return {}
		for entry in next_shop.items:
			if entry.original.id==id:
				wrapper=entry
				break
		if not _merchant_pristine(wrapper) or quote.price!=_merchant_price(wrapper,"sell") or next_buyback.has(id): return {}
		next_shop.items.erase(wrapper)
		next_shop.wallet.gold+=quote.price
		next_buyback[id]=wrapper
	elif action in ["buy","buyback"]:
		var source: Dictionary=next_stock if action=="buy" else next_buyback
		wrapper=source.get(id,{})
		if not _merchant_pristine(wrapper) or _inventory.owns(id) or not _validate_pickup(wrapper.original): return {}
		if _inventory.bag_count()>=_inventory.capacity or quote.price!=_merchant_price(wrapper,action) or next_shop.wallet.gold<quote.price: return {}
		next_shop.wallet.gold-=quote.price
		next_shop.items.append(wrapper)
		source.erase(id)
	else: return {}
	next_economy.receipts.append(receipt)
	next_shop=_gems.workshop(next_shop)
	if next_shop.is_empty() or not _keeps_favorites(next_shop): return {}
	next_economy=_econ.verify_economy(next_economy,next_shop)
	if next_economy.is_empty() or not _validate_equipment(_inventory.equipment(),next_shop): return {}
	var next_cube:=_cube
	if cube_ready():
		next_cube=_resonance.verify(_cube,next_shop,next_economy)
		if next_cube.is_empty(): return {}
	var originals: Array=next_shop.items.map(func(item): return item.original)
	_busy=true
	if not _inventory.apply_workshop_owned(originals,false):
		_busy=false
		return {}
	_shop=next_shop
	_economy=next_economy
	_cube=next_cube
	_merchant_stock=next_stock
	_merchant_buyback=next_buyback
	_stalls[_merchant_id].stock=next_stock
	_stalls[_merchant_id].returns=next_buyback
	_invalidate_preview()
	_merchant_revision+=1
	_inventory.changed.emit()
	changed.emit()
	_busy=false
	return {"receipt":receipt,"action":action,"itemId":id,"gold":quote.price}

func _stored_command_blocked(fields:Dictionary)->bool:
	var id:Variant=fields.get("itemId")
	return id is String and _inventory.is_stashed(id)

func bind_stash_access(character:String,contact:Callable)->bool:
	if not ready() or not _stash_character.is_empty() or character.strip_edges().is_empty() or not contact.is_valid():return false
	_stash_character=character
	_stash_contact=contact
	return true

func _stash_model()->Dictionary:
	if not ready() or _stash_character.is_empty():return {}
	var rev:int=_inventory.revision()
	var ids:Array=_inventory.stash().map(func(item):return item.id)
	var authority:Dictionary={"characterId":_stash_character,"inventoryCapacity":_inventory.capacity,"inventoryRevision":rev,"bagIds":_inventory.bag().map(func(item):return item.id),"stashIds":ids,"equippedIds":_equipped_ids(),"inRefuge":_stash_contact.is_valid() and bool(_stash_contact.call())}
	var state:Dictionary={"schema":"edran-stash-1","characterId":_stash_character,"revision":rev,"ids":ids}
	return {"state":state,"authority":authority} if StashRules.validate(state,authority) else {}

func stash_snapshot()->Dictionary:
	var model:=_stash_model()
	if model.is_empty() or not model.authority.inRefuge:return {}
	return {"characterId":_stash_character,"revision":model.state.revision,"capacity":StashRules.STASH_CAPACITY,"bagCapacity":_inventory.capacity,"bag":_inventory.bag(),"stash":_inventory.stash()}

func stash_quote(id:String,from:String,revision:int)->Dictionary:
	var model:=_stash_model()
	if model.is_empty() or _busy:return {}
	return StashRules.quote_move(model.state,{"itemId":id,"from":from,"to":"stash" if from=="bag" else "bag","revision":revision},model.authority)

func stash_execute(quote:Dictionary)->bool:
	if not ready() or _busy:return false
	var model:=_stash_model()
	if model.is_empty():return false
	var next:=StashRules.commit(model.state,quote,model.authority)
	if next.is_empty():return false
	# The wrapper, gem IDs, affix history and ledger stay in the one workshop.
	# Only ownership location changes, no expensive re-generation or copying.
	_busy=true
	if not _inventory._move_stash(quote.itemId,quote.from,quote.inventoryRevision):
		_busy=false
		return false
	_merchant_revision+=1
	_merchant_pending_receipt=""
	_inventory.changed.emit()
	changed.emit()
	_busy=false
	return true

# Comparison is read-only; offer revision and instance must still be current.
func merchant_piece(offer_id:String,revision:int)->Dictionary:
	if not ready() or revision!=_merchant_revision:return {}
	for action in ["buy","buyback"]:
		if not offer_id.begins_with(action+":"):continue
		var id:=offer_id.trim_prefix(action+":")
		var wrapper:Dictionary=(_merchant_stock if action=="buy" else _merchant_buyback).get(id,{})
		if not wrapper.is_empty() and not _inventory.owns(id):return wrapper.original.duplicate(true)
	return {}

func preview_merchant(offer_id:String,revision:int,cls:String,state:Dictionary,paragon:Dictionary={},atlas_sources:Array=[])->Dictionary:
	var piece:=merchant_piece(offer_id,revision)
	if piece.is_empty() or cls!=_inventory.character_class or state.get("level")!=_inventory.level:return {}
	var wrapper:Dictionary=(_merchant_stock if offer_id.begins_with("buy:") else _merchant_buyback).get(piece.id,{})
	var equipment:Dictionary=_inventory.equipment()
	equipment[piece.slot]=piece
	return _preview_loadout(cls,state,equipment,{},paragon,atlas_sources,wrapper)

func can_drop(id:String)->bool:
	if not ready() or _busy or is_favorite(id) or _inventory.is_stashed(id) or id in _equipped_ids():return false
	if not _inventory.bag().any(func(original):return original.id==id):return false
	for wrapper in _shop.items:
		if wrapper.original.id!=id:continue
		return int(wrapper.get("added",0))==0 and not wrapper.sockets.any(func(g):return g!=null) and _econ.history_for(_economy,id).is_empty() and _validate_pickup(wrapper.original)
	return false

# Transfer only original, unmodified objects. No currency/reward and no
# discarded wrapper history. The arena owns exactly one pickup after this.
func drop_to_ground(id:String)->Dictionary:
	if not can_drop(id):return {}
	var next:Dictionary=_shop.duplicate(true)
	var piece:Dictionary={}
	for i in next.items.size():
		if next.items[i].original.id==id:
			piece=next.items[i].original.duplicate(true)
			next.items.remove_at(i)
			break
	if piece.is_empty():return {}
	next=_gems.workshop(next)
	if next.is_empty() or not _keeps_favorites(next) or _econ.verify_economy(_economy,next).is_empty() or not _validate_equipment(_inventory.equipment(),next):return {}
	if cube_ready() and _resonance.verify(_cube,next,_economy).is_empty():return {}
	_busy=true
	if not _inventory.apply_workshop_owned(next.items.map(func(row):return row.original),false):
		_busy=false
		return {}
	_shop=next
	_merchant_revision+=1
	_merchant_pending_receipt=""
	_inventory.changed.emit()
	changed.emit()
	_busy=false
	return piece
